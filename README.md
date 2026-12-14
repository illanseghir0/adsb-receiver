# ADS-B receiver in MATLAB: from PPM modulation to aircraft on a map

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=illanseghir0/adsb-receiver&file=main.m)

Simulation of the full ADS-B chain, the system airliners use to broadcast their position on 1090 MHz.
It goes from the physical layer (PPM modulation, matched filter, synchronization) up to decoding real 112-bit frames.
The result: the track of an Iberia flight drawn over the Bordeaux area.

Digital communications project, ENSEIRB-MATMECA, Telecommunications, 2nd year (fall 2025). Pair project.

![Decoded trajectory of flight IBE3405 near Bordeaux](figures/trajectory_map.png)

## What the receiver does

1. **PPM modulation and matched filter**: binary pulse-position modulation and maximum-likelihood decision, validated against the theoretical bit error rate.
2. **Power spectral density**: closed-form PSD of the PPM signal, checked against a Welch estimate coded by hand.
3. **CRC-24**: encoding and checking with the ADS-B generator polynomial, used to drop corrupted frames.
4. **Time synchronization**: finds the 8 µs preamble with a normalized correlation that is insensitive to signal attenuation.
5. **Frequency synchronization**: estimates and corrects the carrier offset.
6. **MAC layer**: decodes the DF, CA, AA, ME and PI fields of each frame.
   - It extracts the callsign, altitude and position.
   - Positions are in CPR format and are decoded locally around a reference point (the school).
   - The track is drawn on a map.

## Results

| | |
|---|---|
| ![BER](figures/ber_ppm.png) | ![PSD](figures/psd_welch.png) |
| Simulated bit error rate vs theory Q(√(Eb/N0)), 0 to 10 dB | Welch estimate vs closed-form PSD |

- **Bit error rate**: the simulated curve follows the theoretical curve from 0 to 10 dB.
- **Time synchronization**: 30 out of 30 random delays recovered to the exact sample (no noise).
- **Frequency synchronization**: carrier offsets of up to ±1 kHz estimated with an error under 0.1 Hz, 30 out of 30 tests (no noise).
- **Real frames**: 27 recorded frames decoded. The CRC keeps the valid ones, the callsign is IBE3405 (Iberia), and 25 positions are placed on the map above.
- **Noise and random offsets combined**: there is a clear loss compared with theory (below). Under about 6 dB, synchronization often fails and the error rate stays near 0.5.

| | |
|---|---|
| ![Preamble correlation](figures/time_sync.png) | ![BER with desynchronization](figures/ber_with_desync.png) |
| Preamble detection by normalized correlation | Bit error rate with noise + time and frequency offsets |

The 26-page report, in French, has the derivations (signal expression, matched filter, PSD, Doppler, correlation metric): [`report/report_ts229_fr.pdf`](report/report_ts229_fr.pdf).

## Run it

Base MATLAB is enough: no toolbox is needed. Click **Open in MATLAB Online** above (free MathWorks account), or clone the repository and open it in MATLAB.

- `main.m`: tasks 1, 2 and 6 (modulation and bit error rate, PSD, decoding of the real frames and map). Each section can be run on its own.
- `src/Tests/`: tasks 3 to 5 (CRC, time and frequency synchronization). Run them from that folder.

| Path | Content |
|---|---|
| `main.m`, `modulatePPM.m`, `demodulatePPM.m`, `TEBPPM.m` | PPM chain used by `main.m` (Fse = 20 samples per bit) |
| `src/PHY/` | Physical layer used by the tests: PPM (2·Fse samples per bit), CRC-24, preamble, synchronization, Welch |
| `src/MAC/` | `bit2registre` (frame decoding, CPR), `plot_carte_traj` (map), recorded frames `adsb_msgs.mat` |
| `src/Tests/` | Test scripts for tasks 3 to 5 |

Code comments and figure titles are in French.

## Who did what

Pair project with Mohamed Amine Boussenna:
- **Illan Seghir**: task 2 (PSD); task 6 (MAC layer, frame decoding, CPR positions, map display); the report.
- **Mohamed Amine Boussenna**: task 1 (PPM chain and bit error rate); tasks 3 to 5 (CRC, time and frequency synchronization).

## Changes since the graded version

- **Teaching staff's code removed**: their real-time software-defined-radio application and the reference solutions (`.p` files) are not included. Only our code is here.
- **Map fixed**: the background map was drawn upside down. It is now oriented north-up.
- **No toolbox needed**: `bi2de` and `sinc` were replaced with one-line equivalents. All 27 frames decode exactly as before.

## Credits

Recorded ADS-B frames and project subject: TS229 teaching team, ENSEIRB-MATMECA. Map background: IGN.
