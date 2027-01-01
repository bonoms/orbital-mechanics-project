# Assignment 2 — Planetary Explorer Mission

**Orbital Mechanics (A.Y. 2026/2027) — Politecnico di Milano**  
**Group:** 2602  
**Author:** Mikhail Kalashnikov, Neha Naidu

MATLAB code for Assignment 2: perturbed orbital propagation around Venus (Part A) and real Earth satellite data analysis using JPL HORIZONS ephemerides (Part B).

## Folder Structure

```text
Code/Assignment2/
├── PlanetaryMission_group_2602_a.m   # Part A: Venus orbit analysis (main script)
├── PlanetaryMission_group_2602_b.m   # Part B: Real satellite data analysis (main script)
├── functions_custom/                 # Custom functions developed for Assignment 2
│   ├── car2kep.m                     # Cartesian state -> Keplerian elements
│   ├── car2tnh.m                     # Cartesian vector -> TNH frame
│   ├── celestial_body.m              # Body constants struct builder (via astroConstants)
│   ├── drawer_orbit.m                # 3D orbit plotting with textured body
│   ├── drawer_track.m                # Ground track plotting over body map
│   ├── eph2kep.m                     # Ephemeris struct -> Keplerian element history
│   ├── eph2state.m                   # Ephemeris struct -> Cartesian state history
│   ├── eph2track.m                   # Ephemeris struct -> ground track (lon/lat)
│   ├── horizons2kep.m                # HORIZONS table -> Keplerian element history
│   ├── kep2car.m                     # Keplerian elements -> Cartesian state
│   ├── ode_gauss.m                   # Gauss planetary equations ODE (TNH frame)
│   ├── ode_orbit.m                   # Perturbed 2BP ODE (Cartesian coordinates)
│   ├── perturbations.m               # J2 and solar radiation pressure (SRP) model
│   ├── plotter_kep.m                 # 2x3 Keplerian elements history plotter
│   ├── plotter_sens.m                # Sensitivity heatmaps (delta-e, delta-i)
│   ├── propagate.m                   # Wrapper around ode113 ('direct' or 'gauss')
│   ├── read_horizons.m               # Parser for JPL HORIZONS text files
│   ├── shadow_fraction.m             # Solar disk visibility factor for eclipses
│   ├── sun_position.m                # Sun position in body-centered equatorial frame
│   ├── textures/                     # SunTexture.jpg, VenusTexture.jpg
│   └── tles/                         # 20959 and 27386 HORIZONS/TLE data files
└── functions/                        # WeBeep-provided auxiliary functions
```

> **Note on submission:** `functions/` contains the auxiliary functions provided on WeBeep (`astroConstants`, `uplanet`, `ephMoon`, `ephAsteroids`, `ephNEO`, `lambertMR`, `timeConversion`, etc.). They are included locally for convenience when running, and do not need to be re-uploaded unless modified.

## How to Run

Both entry scripts automatically add `Code/Assignment2` and all its subfolders to the MATLAB path using `fileparts(mfilename('fullpath'))`, so they can be run from any working directory in MATLAB.

### Part A — Nominal Venus Orbit Analysis

Run from the MATLAB Command Window (or open in the Editor and click **Run**):

```matlab
run('Code/Assignment2/PlanetaryMission_group_2602_a.m')
```

This script:
1. Propagates the nominal Venus orbit under unperturbed 2BP and perturbed J2 + SRP dynamics using both Cartesian (`'direct'`) and Gauss (`'gauss'`) formulations.
2. Prints the runtime of both methods and their speedup ratio to the Command Window.
3. Generates figures for:
   - 3D perturbed orbital trajectory around Venus
   - Ground tracks (1 orbital period and 1 Venus sidereal rotation)
   - Keplerian element histories (2BP vs. J2 + SRP, and Gauss minus Direct difference)
   - Moving-average filtered Keplerian elements (spacecraft period and Venus period windows)
   - 1-year sensitivity analysis heatmaps (`Δe` and `Δi`) over ±50% variations in initial semi-major axis and inclination

### Part B — Real Earth Satellite Data Analysis

```matlab
run('Code/Assignment2/PlanetaryMission_group_2602_b.m')
```

This script loads JPL HORIZONS ephemeris data from `functions_custom/tles/` and plots the Keplerian element history over the configured final time window.

## Configuration

- **Sensitivity analysis solver (`PlanetaryMission_group_2602_a.m`):** Set `OPTIONS_PROPAGATOR.solve_method` to `'direct'` or `'gauss'`. The script handles both Cartesian and Keplerian output states automatically.
- **Sensitivity grid resolution (`PlanetaryMission_group_2602_a.m`):** Adjust `n_sma` and `n_inc` (default `25 × 25`).
- **Real satellite selection (`PlanetaryMission_group_2602_b.m`):** Set `norad_id` to `20959` or `27386` (matching the files in `functions_custom/tles/`), and adjust `range_days` (default `60`).

## Requirements

- MATLAB (tested on R2026b)
- No extra toolboxes required beyond base MATLAB
