/** Joins the engines with their results. A result of another engine version is not shown as current. */
export function summarize(engines, results, playable) {
  return engines.map((engine) => {
    const result = results.find((entry) => entry.engine === engine.id);
    const current = result?.version === engine.version.replace(/ LTS$/, '');
    return {
      ...engine,
      playable: playable.includes(engine.id),
      result: current ? result : null,
      outdated: Boolean(result) && !current,
    };
  });
}
