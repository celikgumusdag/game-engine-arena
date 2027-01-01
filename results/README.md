# Results

One JSON file per engine. They come from a measurement, never from editing by hand.

- The files here were made on 1 January 2027 by the workflow **Compare**: seven Linux machines on GitHub **without a graphics card**. Each file holds the median and, under `machines`, what every machine measured.
- `devices/<name>/` is for results from other devices, made with [`bench/measure.ps1`](../bench/measure.ps1). See [Measure on your own device](../README.md#measure-on-your-own-device).

Only compare results that come from the same devices. After a change here, `npm run results` draws the chart and the tables of the README again.
