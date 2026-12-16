// Optional browser audit. Setup and invocation are in CONTRIBUTING.md.
const { execFileSync } = require('node:child_process');
const { readFileSync } = require('node:fs');
const { join, resolve } = require('node:path');
const { chromium } = require('playwright-core');

const root = resolve(__dirname, '..');
const paths = execFileSync('git', ['ls-files', '-z', '*.md', '*.mmd'], { cwd: root })
  .toString().split('\0').filter(Boolean);
const diagrams = [];
for (const path of paths) {
  const content = readFileSync(join(root, path), 'utf8');
  if (path.endsWith('.mmd')) {
    diagrams.push({ path, line: 1, source: content });
    continue;
  }
  const fence = /^([ \t]*)```mermaid[ \t]*\r?\n([\s\S]*?)^\1```[ \t]*\r?$/gm;
  for (const block of content.matchAll(fence)) {
    diagrams.push({
      path,
      line: content.slice(0, block.index).split('\n').length,
      source: block[2],
    });
  }
}
if (!diagrams.length) throw Error('No Mermaid diagrams found');
const bundle = join(require.resolve('mermaid'), '..', 'mermaid.min.js');

(async () => {
  const browser = await chromium.launch();
  try {
    for (const [theme, width] of [['default', 1200], ['dark', 390]]) {
      const page = await browser.newPage({ viewport: { width, height: 900 } });
      await page.setContent('<meta charset="utf-8"><main></main>');
      await page.addScriptTag({ path: bundle });
      const findings = await page.evaluate(async ({ diagrams, theme }) => {
        mermaid.initialize({ startOnLoad: false, securityLevel: 'strict', theme });
        const output = document.querySelector('main');
        const failures = [];
        for (const [i, diagram] of diagrams.entries()) {
          const { path, line, source } = diagram;
          const scope = path + ':' + line;
          try {
            const { svg } = await mermaid.render('graph-' + i, source);
            output.innerHTML = svg;
            const graph = output.querySelector('svg');
            if (!graph) throw Error('No SVG');
            if (!graph.querySelector('text')) throw Error('No SVG text labels');
            if (graph.querySelector('foreignObject')) {
              throw Error('HTML labels can clip; use the SVG-label options in CONTRIBUTING.md');
            }
            const { x, y, width, height } = graph.viewBox.baseVal;
            if (!(width > 0 && height > 0)) throw Error('Empty SVG viewport');
            const toSvg = graph.getScreenCTM().inverse();
            for (const label of graph.querySelectorAll('text')) {
              if (!label.textContent.trim()) continue;
              const box = label.getBoundingClientRect();
              const top = new DOMPoint(box.left, box.top).matrixTransform(toSvg);
              const bottom = new DOMPoint(box.right, box.bottom).matrixTransform(toSvg);
              const tolerance = 2;
              if (top.x < x - tolerance || top.y < y - tolerance ||
                  bottom.x > x + width + tolerance || bottom.y > y + height + tolerance) {
                failures.push(scope + ': text outside the SVG viewport: ' + label.textContent.trim());
              }
            }
          } catch (error) {
            failures.push(scope + ': ' + String(error));
          } finally {
            output.replaceChildren();
          }
        }
        return failures;
      }, { diagrams, theme });
      console.log(`${theme} / ${width}px: ${diagrams.length} diagrams checked, ${findings.length} findings`);
      for (const failure of findings) console.error(failure);
      if (findings.length) process.exitCode = 1;
      await page.close();
    }
  } finally {
    await browser.close();
  }
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
