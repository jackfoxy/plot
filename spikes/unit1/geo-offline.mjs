// Unit 1 spike: do plotly.js 4.3.1 geo charts render with no network?
//
//   node spikes/unit1/geo-offline.mjs <dir with plotly bundles>
//
// Serves the bundles from a fake origin, aborts and logs every other
// request, renders a scattergeo and a choropleth, and reports what the page
// asked the network for and how many map paths it drew.

import path from 'node:path';
import fs from 'node:fs';
import {createRequire} from 'node:module';

const require = createRequire(import.meta.url);
const {chromium} = require(path.resolve(
  path.dirname(new URL(import.meta.url).pathname),
  '../../../urui/node_modules/playwright'));

const dir = process.argv[2];
const origin = 'http://plot.test';
const cases = [
  ['full bundle, no geo assets', ['plotly.min.js']],
  ['full bundle + geo assets', ['plotly.min.js', 'plotly-geo-assets.js']],
  ['geo bundle + geo assets', ['plotly-geo.min.js', 'plotly-geo-assets.js']],
  ['assets, glue, full bundle', ['plotly-geo-assets.js', '#glue', 'plotly.min.js']],
  ['assets, glue, geo bundle', ['plotly-geo-assets.js', '#glue', 'plotly-geo.min.js']],
];
// 4.3.1's geo-assets wrapper sets window.Plotly to {topojson, version};
// plotly reads window.PlotlyGeoAssets. The glue moves it there before the
// real bundle replaces window.Plotly.
const glue = '<script>window.PlotlyGeoAssets = window.Plotly;</script>';

const browser = await chromium.launch();
for (const [label, scripts] of cases) {
  const page = await browser.newPage();
  const outside = [];
  await page.route('**/*', (route) => {
    const url = route.request().url();
    if (url.startsWith(origin)) {
      const file = path.join(dir, url.slice(origin.length + 1));
      if (url === `${origin}/`) {
        const tags = scripts.map((s) =>
          s === '#glue' ? glue : `<script src="/${s}"></script>`);
        return route.fulfill({contentType: 'text/html',
          body: `<!doctype html><div id="g"></div>${tags.join('')}`});
      }
      if (fs.existsSync(file)) {
        return route.fulfill({contentType: 'text/javascript',
          body: fs.readFileSync(file)});
      }
    }
    outside.push(url);
    return route.abort();
  });
  await page.goto(`${origin}/`);
  const result = await page.evaluate(async () => {
    const data = [
      {type: 'scattergeo', lon: [-74, 2.35, 139.7], lat: [40.7, 48.9, 35.7],
        mode: 'markers'},
      {type: 'choropleth', locations: ['USA', 'FRA', 'JPN'], z: [1, 2, 3]},
    ];
    try {
      await Promise.race([
        Plotly.newPlot('g', data, {geo: {scope: 'world'}}),
        new Promise((_, no) => setTimeout(() => no(new Error('timeout')), 15000)),
      ]);
    } catch (e) {
      return {error: String(e)};
    }
    const g = document.getElementById('g');
    return {
      countries: g.querySelectorAll('.layer.countries path, path.countries')
        .length,
      choropleth: g.querySelectorAll('.choroplethlocation').length,
      landPaths: g.querySelectorAll('.layer.land path').length,
      assets: typeof window.PlotlyGeoAssets === 'object' ?
        Object.keys(window.PlotlyGeoAssets.topojson ?? {}).length : 0,
    };
  });
  console.log(JSON.stringify({label, result, outside}));
  await page.close();
}
await browser.close();
