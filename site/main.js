const known = (key, show) => (result) => (result[key] === undefined ? '–' : show(result));

const METRICS = [
  ['Stress score', ({ stressScore }) => stressScore.toLocaleString('en')],
  ['Package size', known('packageBytes', ({ packageBytes }) => `${(packageBytes / 1e6).toFixed(1)} MB`)],
  ['Startup', known('startupMs', ({ startupMs }) => `${(startupMs / 1000).toFixed(2)} s`)],
  ['Memory', known('memoryBytes', ({ memoryBytes }) => `${Math.round(memoryBytes / 1e6)} MB`)],
  ['Build time', known('buildSeconds', ({ buildSeconds }) => `${buildSeconds} s`)],
  ['Lines of code', ({ linesOfCode }) => linesOfCode.toLocaleString('en')],
];

function element(tag, properties = {}, ...children) {
  const node = Object.assign(document.createElement(tag), properties);
  node.append(...children);
  return node;
}

function engineCard(engine, index) {
  return element(
    'li',
    {},
    element('span', { className: 'rank' }, String(index + 1)),
    element('span', { className: 'name' }, engine.name, element('small', {}, `${engine.version}, ${engine.language}`)),
    engine.playable
      ? element('a', { className: 'play', href: `play/${engine.id}/`, ariaLabel: `Play the ${engine.name} version` }, 'Play')
      : element('span', { className: 'muted' }, 'Coming soon'),
  );
}

function resultRow({ name, result, outdated }) {
  const cells = METRICS.map(([, show]) => element('td', {}, result ? show(result) : '–'));
  const label = outdated ? `${name} (to be measured again)` : name;
  return element('tr', {}, element('th', { scope: 'row' }, label), ...cells);
}

function note(engines) {
  const machines = new Set(engines.filter(({ result }) => result).map(({ result }) => Object.values(result.machine).slice(0, 2).join(', ')));
  if (!machines.size) return 'Nothing is measured yet.';
  return `Measured on: ${[...machines].join('; ')}. Without a graphics card the numbers do not show how a normal PC performs: results from devices with graphics cards are still needed.`;
}

for (const type of ['gesturestart', 'dblclick']) {
  document.addEventListener(type, (event) => event.preventDefault(), { passive: false });
}

const { version, engines } = await (await fetch('data.json')).json();
document.querySelector('#engines').append(...engines.map(engineCard));
document.querySelector('#head').append(
  element('tr', {}, ...['Engine', ...METRICS.map(([title]) => title)].map((title) => element('th', { scope: 'col' }, title))),
);
document.querySelector('#rows').append(...engines.map(resultRow));
document.querySelector('#note').textContent = note(engines);
document.querySelector('#version').textContent = `Version ${version}`;
