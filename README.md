# Four-Bar Linkage Simulation (MATLAB)

Simulate and visualize a planar **four‑bar linkage** over a full crank rotation for multiple configurations and automatically export smooth videos (AVI) per configuration. This repository contains a single MATLAB script that:
- Sweeps the input crank angle (0° → 360°).
- Solves the coupler/rocker positions via **circle–circle intersections** with **branch continuity** (no jumping between assembly modes).
- Plots the mechanism frame‑by‑frame and writes a video for each configuration.

---

## 📦 Contents

- `fourbar_simulation_configwise.m` — Main script with plotting, kinematics, and video export.
- Outputs (generated at runtime): `fourbar_fullcycle_cfg_<i>.avi` — One per configuration.

---

## ✨ What the script does

For each configuration (pair of crank and rocker lengths), the script:

1. Fixes the ground link \( \overline{OC} \) horizontally with length `L0` (O at `[0,0]`, C at `[L0,0]`).
2. Rotates the crank \( \overline{OA} \) with length `L1` by `theta2 = 0:2:360` degrees.
3. Computes point **B** by intersecting two circles:
   - Circle centered at **A** with radius `L2` (coupler length).
   - Circle centered at **C** with radius `L3` (rocker length).
4. Chooses the correct intersection to **maintain branch continuity** (stays on the same assembly mode from frame to frame).
5. Computes angles \( \theta_3 = \angle(AB) \) and \( \theta_4 = \angle(CB) \) (used internally, helpful for analysis).
6. Draws the mechanism and writes all frames to an **AVI** video per configuration.

---

## 🧮 Kinematics (circle–circle intersection)

Given centers \( C_1=(x_1,y_1) \), \( C_2=(x_2,y_2) \) and radii \( r_1, r_2 \), the intersection points exist if
\[
|r_1 - r_2| \le d \le r_1 + r_2, \quad d=\sqrt{(x_2-x_1)^2+(y_2-y_1)^2}.
\]
The midpoint of the chord is
\[
a = \frac{r_1^2 - r_2^2 + d^2}{2d}, \quad (x_m,y_m) = C_1 + \frac{a}{d}\,(dx,dy),
\]
and the offset to the two intersections is
\[
h=\sqrt{\max(r_1^2-a^2,\,0)}, \quad (r_x,r_y)=\frac{h}{d}(-dy,dx).
\]
Thus
\[
P_{1,2} = (x_m \pm r_x,\; y_m \pm r_y).
\]

The script chooses between \( P_1 \) and \( P_2 \) using the previous frame’s **B** to keep the same branch; for the first valid frame it picks the upper intersection by default.

---

## ✅ Requirements

- **MATLAB** R2019b or newer recommended (earlier versions likely fine; uses `VideoWriter`, `getframe`, `atan2`, etc.).
- No third‑party toolboxes required.

> Tip: For very high‑resolution videos or alternative codecs, MATLAB’s `VideoWriter` may require specific profiles supported by your platform.

---

## 🚀 How to run

1. **Clone** or download your repo containing `fourbar_simulation_configwise.m`.
2. Open MATLAB and **set the working directory** to the folder containing the script.
3. Run:
   ```matlab
   fourbar_simulation_configwise
   ```
4. On completion, you’ll see messages like:
   ```
   Video saved: fourbar_fullcycle_cfg_1.avi
   ...
   All configuration videos generated successfully.
   ```

The AVI files will be saved in the current folder.

---

## 🔧 Key parameters (edit inside the script)

```matlab
% Ground length (O at [0,0], C at [L0,0])
L0 = 7;

% Crank input sweep (degrees)
theta2 = 0:2:360;     % ↓ smaller step => smoother motion, larger file
theta2_rad = deg2rad(theta2);

% Link lengths
L2 = 4.5;             % coupler length (fixed across configs)
configs = [           % [L1  L3] per configuration (crank, rocker)
    3    7.5;
    4    6;
    2.5  8
];

% Video settings
v.FrameRate = 100;    % smoothness vs. file size
```

**What each length means:**
- `L0`: fixed ground distance \( OC \).
- `L1`: crank length \( OA \) (varies per configuration).
- `L2`: coupler length \( AB \) (constant in this script).
- `L3`: rocker length \( BC \) (varies per configuration).

**Plot settings (inside the loop):**
```matlab
axis equal;
axis([-5 15 -5 10]);  % adjust to fit your mechanism’s workspace
grid on;
```

---

## 🧭 Assembly modes & branch continuity

At many crank angles the two circles intersect at **two** points. Without care, animations “flip” between branches. This script:
- Remembers the previous B (`Bprev`) and picks the intersection **closest** to it.
- If entering a valid region from an invalid one, it chooses the **upper** point to start (you can change that rule).
- If at some angle there’s **no intersection** (mechanism is over‑constrained for that pose), it uses the last valid **B** to keep the video continuous.

You can change the initial choice to the lower branch by swapping the `>=` condition when `Bprev` is `NaN`.

---

## 🧪 Grashof / motion feasibility (optional check)

The script purposely **doesn’t** filter configurations by Grashof criteria; it will still render motion by carrying over the last valid pose when intersections disappear. If you want only physically consistent full rotations, add a pre‑check:

- Sort links \( s \le p \le q \le l \); **Grashof** if \( s + l \le p + q \).  
- In a classic four‑bar with fixed \( OC \), the shortest link must be the **crank** for full rotation.

*(This check is not implemented in the provided script but is useful if you want to avoid “stall” regions.)*

---

## 🖼️ Output

- One **AVI** per configuration: `fourbar_fullcycle_cfg_<cfg>.avi`
- Default frame rate: **100 fps** for smooth playback.
- Resolution matches your figure window size. Increase the on‑screen figure dimensions to export higher‑resolution videos.

**Export MP4 instead of AVI (optional):**
```matlab
v = VideoWriter(videoName, 'MPEG-4'); % Requires platform support
v.Quality = 95;                       % optional
v.FrameRate = 60;                     % example
```

---

## 🛠️ Customization Ideas

- **Finer sweep**: use `theta2 = 0:1:360` (smoother, larger files).
- **Workspace‑aware axes**: compute bounding box of all A and B over the cycle, set `axis` accordingly.
- **Trail / coupler curve**: keep history of a coupler point to plot its path.
- **Angle/time plots**: store `theta3`, `theta4` arrays and plot vs `theta2`.
- **Pause/record toggle**: add a flag to enable/disable video output while developing.

---

## 🧯 Troubleshooting

- **Video file is empty or very small**  
  Ensure the figure is visible and `getframe(fig)` returns image data. On some platforms, headless mode can cause empty frames.

- **“No intersection” messages or visual jumps**  
  This is expected for non‑Grashof or borderline geometries at certain angles. Reduce `L1` or `L3`, or apply a Grashof check.

- **Playback is choppy**  
  Lower `v.FrameRate` or increase `theta2` step size (e.g., `0:3:360`).

- **Codec not supported**  
  Use `VideoWriter(videoName, 'MPEG-4')` where supported, or MATLAB’s default AVI on Windows.

---

## 📚 File structure (suggested)

```
.
├── fourbar_simulation_configwise.m
├── README.md
└── output/
    ├── fourbar_fullcycle_cfg_1.avi
    ├── fourbar_fullcycle_cfg_2.avi
    └── fourbar_fullcycle_cfg_3.avi
```

You can change the script to save videos into `output/` by prefixing `videoName` with `'output/'` and creating the folder if missing.

---

## 🤝 Contributing

- Open an issue for bugs/ideas.
- If you generalize the code (e.g., arbitrary ground orientation, Grashof validation, coupler‑curve plotting), PRs welcome!

---

## 📄 License

Choose a license suitable for your project (e.g., MIT, BSD‑3‑Clause, Apache‑2.0). Example MIT header:

```
MIT License — Copyright (c) YEAR YOUR_NAME
Permission is hereby granted, free of charge, to any person obtaining a copy
...
```

---

## 🙌 Acknowledgments

- Classic four‑bar kinematics via circle–circle intersection and atan2 computations.
- MATLAB’s `VideoWriter` and graphics pipeline.

---

