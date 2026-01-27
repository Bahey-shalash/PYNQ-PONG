# PYNQ-PONG

A Swiss-themed Pong game implemented in VHDL on the PYNQ-Z2 FPGA, featuring a real-time Mandelbrot fractal background and custom pixel-art sprites.

![Game Over Screen](docs/game_over.png)

## Demo

### Gameplay

<!-- Upload PYNQ_PONG.mp4 to GitHub Issues and paste the generated URL below -->
https://github.com/user-attachments/assets/REPLACE_WITH_GAMEPLAY_VIDEO_URL

### Project Presentation

<!-- Upload video_presentation.mp4 to GitHub Issues and paste the generated URL below -->
https://github.com/user-attachments/assets/REPLACE_WITH_PRESENTATION_VIDEO_URL

## Features

- **Real-time Mandelbrot Fractal Background** - Computed on-FPGA using Q3.15 fixed-point arithmetic
- **Custom VGA Controller** - 1024x768 @ 70Hz with 4-bit RGB (4096 colors)
- **Swiss Fondue Theme** - Paddle rendered as a terracotta caquelon with melted cheese
- **Multiple Ball Sprites** - Switch between potato, broccoli, and a secret Easter egg
- **Score Display** - Real-time score tracking with custom bitmap font
- **Game Over Screen** - Centered bubble-letter text with dimmed background

## System Architecture

![System Architecture](docs/images/system_architecture.png)

The design consists of four main components connected in a pipeline:

| Component | Description |
|-----------|-------------|
| **VGA Controller** | Generates timing signals (HS, VS) and pixel coordinates (X, Y) |
| **Background Frame Buffer** | Stores Mandelbrot fractal, indexed by current pixel coordinates |
| **Mandelbrot Calculator** | Iteratively computes z = z² + c for each pixel at startup |
| **Sprite Logic** | Overlays ball, paddle, and text on the background |
| **Game Controller** | FSM managing ball physics, paddle input, collisions, and score |

## Hardware Requirements

| Component | Specification |
|-----------|---------------|
| **FPGA Board** | [PYNQ-Z2](https://www.tulembedded.com/FPGA/ProductsPYNQ-Z2.html) (Xilinx Zynq-7020) |
| **Display** | VGA monitor (1024x768 @ 70Hz capable) |
| **VGA Interface** | [Digilent PmodVGA](https://digilent.com/reference/pmod/pmodvga/start) |
| **Input** | On-board push buttons (BTN0: Left, BTN1: Right, BTN2: Sprite Switch) |

## Technical Specifications

### VGA Timing (1024x768 @ 70Hz)

| Parameter | Horizontal | Vertical |
|-----------|------------|----------|
| Display | 1024 px | 768 px |
| Front Porch | 24 px | 3 lines |
| Sync Pulse | 136 px | 6 lines |
| Back Porch | 144 px | 29 lines |
| **Total** | **1328 px** | **806 lines** |
| Polarity | Negative | Negative |

**Pixel Clock:** 75 MHz (derived from 125 MHz input via MMCM)

### Mandelbrot Generator

| Parameter | Value |
|-----------|-------|
| Fixed-Point Format | Q3.15 (3 integer + 15 fractional bits) |
| Complex Plane | Re: [-2, 1], Im: [-1, 0.875] |
| Max Iterations | 256 |
| Escape Threshold | \|z\|² ≥ 4 |

### Game Parameters

| Parameter | Value |
|-----------|-------|
| Ball Size | 32 × 32 pixels |
| Ball Speed | 2 px/frame (140 px/sec @ 70Hz) |
| Paddle Size | 112 × 48 pixels |
| Paddle Speed | 10 px/frame (700 px/sec @ 70Hz) |
| Frame Rate | 70 Hz (VSync locked) |

## Project Structure

```
PYNQ-PONG/
├── src/                          # VHDL source files
│   ├── dsd_prj_pkg.vhdl          # Central configuration package
│   ├── mandelbrot_top.vhdl       # Top-level entity
│   ├── vga_controller.vhdl       # VGA timing generator
│   ├── vga_x_counter.vhdl        # Horizontal pixel counter
│   ├── vga_y_counter.vhdl        # Vertical line counter
│   ├── mandelbrot.vhdl           # Fractal generator FSM
│   ├── pong_fsm.vhdl             # Game logic FSM
│   ├── ball_multi_sprite.vhdl    # Sprite multiplexer
│   ├── ball_sprite.vhdl          # Potato sprite (32×32)
│   ├── broccoli.vhdl             # Broccoli sprite (32×32)
│   ├── burg.vhdl                 # Easter egg sprite (64×64)
│   ├── plate_sprite.vhdl         # Fondue caquelon paddle
│   ├── sprite_selector.vhdl      # Button-controlled sprite cycling
│   ├── text_display.vhdl         # Score and game over renderer
│   ├── mandelbrot_tb.vhdl        # Testbench for fractal generator
│   └── ViewTBImgFile.m           # MATLAB visualization script
├── constr/                       # Constraint files
│   └── PYNQ-Z2_v1.0.xdc          # Pin assignments and timing
├── pynq/                         # Board support files
│   └── board_files/              # PYNQ-Z2 board definition
├── tools/                        # Sprite generation tools
│   ├── sprite_converter.c        # PNG to VHDL ROM converter
│   ├── sprite_gui.py             # GUI for sprite conversion
│   └── Makefile                  # Build sprite converter library
├── docs/                         # Documentation
│   ├── images/                   # Architecture diagrams
│   ├── DSD-Project.pdf           # Project specification
│   ├── DSD-Lab5_vga.pdf          # VGA controller lab
│   ├── DSD-Lab6_memory.pdf       # Frame buffer lab
│   ├── DSD-Lab7_pong.pdf         # Pong game lab
│   ├── DSD-Lab8_mandelbrot.pdf   # Mandelbrot lab
│   ├── PYNQ_PONG.mp4             # Gameplay video
│   └── video_presentation.mp4   # Project presentation
└── work_lab08_mandelbrot/        # Vivado project directory
```

## Getting Started

### Prerequisites

- **Xilinx Vivado** 2023.1 or later (tested with 2024.1)
- **PYNQ-Z2** board with power supply
- **PmodVGA** module connected to PMODA/PMODB headers
- **VGA monitor** and cable

### Building

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Bahey-shalash/PYNQ-PONG.git
   cd PYNQ-PONG
   ```

2. **Open Vivado project:**
   ```bash
   cd work_lab08_mandelbrot
   vivado work_lab08_mandelbrot.xpr
   ```

3. **Generate bitstream:**
   - Click "Generate Bitstream" in Vivado
   - Wait for synthesis, implementation, and bitstream generation

4. **Program the FPGA:**
   - Connect PYNQ-Z2 via USB
   - Open Hardware Manager → Auto Connect → Program Device

### Controls

| Button | Action |
|--------|--------|
| **BTN0** | Move paddle left |
| **BTN1** | Move paddle right |
| **BTN0 + BTN1** | Start game / Restart after game over |
| **BTN2** | Cycle ball sprite (potato → broccoli → Easter egg) |

## Simulation

To verify the Mandelbrot generator in simulation:

1. Run behavioral simulation of `mandelbrot_tb.vhdl`
2. The testbench writes iteration counts to `ImgDataFile`
3. Visualize in MATLAB:
   ```matlab
   ViewTBImgFile("../work_lab08_mandelbrot/work_lab08_mandelbrot.sim/sim_1/behav/xsim/ImgDataFile");
   ```

![Mandelbrot Testbench Output](src/mandelbrot_tb.png)

## Sprite Converter Tool

Custom sprites can be generated from PNG images:

```bash
cd tools
make                              # Build the converter library
python sprite_gui.py              # Launch GUI
```

The tool converts 32×32 or 64×64 PNG images to VHDL ROM lookup tables with automatic palette extraction.

## Authors

- **Bahey Shalash** - [GitHub](https://github.com/baheyshalash)
- **Hugo Svolgaard** - [GitHub](https://github.com/svolgaar)  


## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

*Developed as part of the Digital System Design (DSD) course at EPFL, Fall 2024*
