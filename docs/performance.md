# Phase 8 rendering check

Godot 4.8 stable, Linux, Compatibility, Mesa llvmpipe (software OpenGL on a virtual X display), dummy audio driver, V-Sync disabled. Each row is one run. The test warms up for 40 frames and times 240 rendered frames of the same throttle and boost sequence in the lower valley. Fixed 60 Hz simulation input advances two physics steps per frame. FPS is measured using elapsed wall time, not the configured simulation rate.

| Build | Window | Detail | Seconds | Average FPS |
| --- | --- | --- | ---: | ---: |
| 0.7 | 1152 × 648 | Full | 7.094 | 33.83 |
| 0.8 | 1152 × 648 | Full | 6.521 | 36.81 |
| 0.8 | 1152 × 648 | Low | 3.988 | 60.18 |
| 0.8 | 960 × 540 | Low | 3.949 | 60.78 |

Run on a machine with a display from the project directory.

    godot --audio-driver Dummy --disable-vsync --fixed-fps 60 -s tests/benchmark.gd
    godot --audio-driver Dummy --disable-vsync --fixed-fps 60 -s tests/benchmark.gd -- --low

The low setting removes decorative scenery and tread effects and lowers exhaust particle counts. Collision shapes, handling, gust cues, platform geometry and navigation are unchanged. The test does not establish sustained 60 FPS throughout the course or performance on Apple Silicon. F3 shows the live rate during normal gameplay.
