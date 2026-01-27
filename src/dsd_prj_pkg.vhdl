--=============================================================================
-- File: dsd_prj_pkg.vhdl
--=============================================================================
-- Package:     dsd_prj_pkg
-- Description: Central configuration package for the PYNQ-PONG project.
--              Defines all timing parameters, bitwidths, game constants,
--              Mandelbrot fractal parameters, and color palettes used
--              throughout the design.
--
-- Contents:
--   - VGA timing constants for 1024x768@70Hz (75 MHz pixel clock)
--   - Coordinate and color bitwidth definitions
--   - Memory interface parameters (16-bit addr, 12-bit data)
--   - Pong game dimensions (ball: 32x32, plate: 112x48 pixels)
--   - Mandelbrot Q3.15 fixed-point constants
--   - Swiss fondue caquelon sprite layout constants
--   - Color palette definitions (terracotta pot, cheese, text)
--
-- Reference:   http://tinyvga.com/vga-timing/1024x768@70Hz
--              https://projectf.io/posts/video-timings-vga-720p-1080p/
--
-- Target:      PYNQ-Z2 (Xilinx Zynq-7000)
-- Authors:     Bahey Shalash, Hugo Svolgaard
-- Course:      Digital System Design (DSD) - EPFL
-- Version:     1.0
-- Date:        2025-12-13
--=============================================================================
-- Standard library
LIBRARY ieee;
-- Standard packages
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

--=============================================================================
--
-- dsd_prj_pkg
--
-- @brief This file specifies the parameters used for the VGA controller, pong and mandelbrot circuits
--
-- The parameters are given here http://tinyvga.com/vga-timing/1024x768@70Hz
-- with a more elaborate explanation at https://projectf.io/posts/video-timings-vga-720p-1080p/
--
-- Briefly, the video timing for horizontal and vertical follows:
--    active pixels --> front porch --> sync --> back porch --> active pixels
-- During the sync period, we give a sync signal with the value of the polarity below.
--=============================================================================

PACKAGE dsd_prj_pkg IS

  -----------------------------------------------------------------------------
  -- BITWIDTHS
  -----------------------------------------------------------------------------
  CONSTANT COLOR_BW : NATURAL := 4; -- Each colour LED is 4 bits
  CONSTANT COORD_BW : NATURAL := 12; -- 12 bits should accommodate any screen size we can consider
  -----------------------------------------------------------------------------
  -- HORIZONTAL TIMING PARAMETERS (RAW)
  -----------------------------------------------------------------------------
  CONSTANT HS_DISPLAY : NATURAL := 1024; -- Display width in pixels
  CONSTANT HS_FRONT_PORCH : NATURAL := 24; -- Front porch length (pixels)
  CONSTANT HS_PULSE : NATURAL := 136; -- Sync pulse (pixels)
  CONSTANT HS_BACK_PORCH : NATURAL := 144; -- Back porch (pixels)
  CONSTANT HS_POLARITY : STD_LOGIC := '0'; -- Negative polarity → active LOW
  -----------------------------------------------------------------------------
  -- VERTICAL TIMING PARAMETERS (RAW)
  -----------------------------------------------------------------------------
  CONSTANT VS_DISPLAY : NATURAL := 768; -- Display height in pixels
  CONSTANT VS_FRONT_PORCH : NATURAL := 3; -- Front porch (lines)
  CONSTANT VS_PULSE : NATURAL := 6; -- Sync pulse (lines)
  CONSTANT VS_BACK_PORCH : NATURAL := 29; -- Back porch (lines)
  CONSTANT VS_POLARITY : STD_LOGIC := '0'; -- Vertical sync polarity
  -----------------------------------------------------------------------------
  -- TOTAL COUNTS (DERIVED)

  CONSTANT HS_TOTAL : NATURAL := HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE + HS_BACK_PORCH;
  CONSTANT VS_TOTAL : NATURAL := VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE + VS_BACK_PORCH;
  -----------------------------------------------------------------------------
  -- SYNC START/END (INCLUSIVE START, EXCLUSIVE END)
  -----------------------------------------------------------------------------
  CONSTANT HS_SYNC_START : NATURAL := HS_DISPLAY + HS_FRONT_PORCH;
  CONSTANT HS_SYNC_END : NATURAL := HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE;

  CONSTANT VS_SYNC_START : NATURAL := VS_DISPLAY + VS_FRONT_PORCH;
  CONSTANT VS_SYNC_END : NATURAL := VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE;
  -----------------------------------------------------------------------------
  -- UNSIGNED VERSIONS FOR DIRECT COMPARISON (AVOIDS CASTING)
  -----------------------------------------------------------------------------
  CONSTANT HS_TOTAL_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(HS_TOTAL, COORD_BW);

  CONSTANT VS_TOTAL_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(VS_TOTAL, COORD_BW);

  CONSTANT HS_SYNC_START_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(HS_SYNC_START, COORD_BW);

  CONSTANT HS_SYNC_END_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(HS_SYNC_END, COORD_BW);

  CONSTANT VS_SYNC_START_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(VS_SYNC_START, COORD_BW);

  CONSTANT VS_SYNC_END_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(VS_SYNC_END, COORD_BW);

  CONSTANT HS_DISPLAY_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(HS_DISPLAY, COORD_BW);

  CONSTANT VS_DISPLAY_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(VS_DISPLAY, COORD_BW);

  -- Memory parameters
  CONSTANT MEM_ADDR_BW : NATURAL := 16;
  CONSTANT MEM_DATA_BW : NATURAL := 12; -- 3 * COLOR_BW

  -- Pong parameters (in pixels)

  CONSTANT TILE_SIZE : NATURAL := 4; -- 4x4 pixels per sprite tile

  -- Updated ball/potato sprite dimensions
  CONSTANT BALL_WIDTH : NATURAL := 32;
  CONSTANT BALL_HEIGHT : NATURAL := 32;

  CONSTANT BALL_STEP_X : NATURAL := 2;
  CONSTANT BALL_STEP_Y : NATURAL := 2;

  CONSTANT PLATE_WIDTH : NATURAL := 112; -- was 70
  CONSTANT PLATE_HEIGHT : NATURAL := 48; -- was 10
  CONSTANT PLATE_STEP_X : NATURAL := 10;

  -- Y position (in screen coordinates) where the ball should "hit" the caquelon
  -- We take the top of the cheese/body: one TILE below the top of the sprite.
  CONSTANT PLATE_COLLISION_Y : NATURAL := VS_DISPLAY - PLATE_HEIGHT + TILE_SIZE;

  -------------------------------------------------------------------------------
  -- Mandelbrot parameters (lab 8)
  -------------------------------------------------------------------------------

  -- Use QNi.Nf notation, with Ni being number of integer bits WITH sign and Nf number of fractional bits
  -- Use UQNi.Nf notation for unsigned, with Ni being just the number of integer bits WITHOUT sign
  CONSTANT N_INT : NATURAL := 3; -- # Integer bits (plus sign-bit)
  CONSTANT N_FRAC : NATURAL := 15; -- # Fractional bits
  CONSTANT N_BITS : NATURAL := N_INT + N_FRAC;

  CONSTANT ITER_LIM : NATURAL := 2 ** (2 + N_FRAC); -- Represents 2^2 in UQ3.15 (100.000000000000000)
  CONSTANT MAX_ITER : NATURAL := 256; -- Maximum iteration bumber before stopping

  -- Start at (-2, -1) = (0b110, 0b111) on the complex plane. As the Mandelbrot fractal is symmetric
  -- along the real axis, this can be used to draw the Mandelbrot fractal similar to starting at (-2, 1).
  -- The benefit of starting at (-2, -1) is that we only have to ADD the increments to C_RE_0 and C_IM_0
  -- instead of having to subtract the increment C_IM_INC from C_IM_0 to go down the imaginary axis
  CONSTANT C_RE_0 : signed(N_BITS - 1 DOWNTO 0) := to_signed(-2 * (2 ** N_FRAC), N_BITS); -- Q3.15
  CONSTANT C_IM_0 : signed(N_BITS - 1 DOWNTO 0) := to_signed(-1 * (2 ** N_FRAC), N_BITS); -- Q3.15

  -- Increment by 3*2^(-10) and 5*2^(-11) for real and imaginary, respectively.
  -- For real (X), starting at -2 with 1024 = 2^10 pixels, we end at -2 + 2^10 * 3 * 2^(-10) = -2 + 3 = 1
  -- For imaginary (Y), starting at -1 with 768 pixels, we end at -1 + 768*5*2^(-11) = 0.875
  CONSTANT C_RE_INC : signed(N_BITS - 1 DOWNTO 0) := to_signed(3 * 2 ** (-10 + N_FRAC), N_BITS); -- Q3.15
  CONSTANT C_IM_INC : signed(N_BITS - 1 DOWNTO 0) := to_signed(5 * 2 ** (-11 + N_FRAC), N_BITS); -- Q3.15

  -- Score display parameters
  CONSTANT SCORE_DIGIT_WIDTH : NATURAL := 8;
  CONSTANT SCORE_DIGIT_HEIGHT : NATURAL := 12;
  CONSTANT SCORE_MAX : NATURAL := 999; -- Maximum score we can display

  -- Game over text positioning
  CONSTANT TEXT_CHAR_WIDTH : NATURAL := 8;
  CONSTANT TEXT_CHAR_HEIGHT : NATURAL := 12;

  CONSTANT TILE : NATURAL := TILE_SIZE; --Shorthand for tile-based layout
  CONSTANT SPR_W : NATURAL := PLATE_WIDTH; -- Sprite width
  CONSTANT SPR_H : NATURAL := PLATE_HEIGHT; -- Sprite height

  -- Pot dimensions (wider, rounder caquelon)
  CONSTANT POT_X0 : NATURAL := 2 * TILE;
  CONSTANT POT_X1 : NATURAL := SPR_W - 2 * TILE;
  CONSTANT POT_Y0 : NATURAL := 2 * TILE;
  CONSTANT POT_Y1 : NATURAL := SPR_H - 3 * TILE;

  -- Handle dimensions
  CONSTANT HANDLE_Y0 : NATURAL := 4 * TILE;
  CONSTANT HANDLE_Y1 : NATURAL := 7 * TILE;
  CONSTANT HANDLE_L_X0 : NATURAL := 0;
  CONSTANT HANDLE_L_X1 : NATURAL := 2 * TILE;
  CONSTANT HANDLE_R_X0 : NATURAL := SPR_W - 2 * TILE;
  CONSTANT HANDLE_R_X1 : NATURAL := SPR_W;

  -- Cheese surface
  CONSTANT CHEESE_X0 : NATURAL := POT_X0 + 2 * TILE;
  CONSTANT CHEESE_X1 : NATURAL := POT_X1 - 2 * TILE;
  CONSTANT CHEESE_Y0 : NATURAL := POT_Y0;
  CONSTANT CHEESE_Y1 : NATURAL := POT_Y0 + 4 * TILE;

  -- Base/feet
  CONSTANT BASE_Y0 : NATURAL := POT_Y1;
  CONSTANT BASE_Y1 : NATURAL := SPR_H;

  -- Color palette for terracotta pot
  CONSTANT POT_BASE_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1100";
  CONSTANT POT_BASE_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0101";
  CONSTANT POT_BASE_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";

  CONSTANT POT_DARK_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1000";
  CONSTANT POT_DARK_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";
  CONSTANT POT_DARK_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";

  CONSTANT POT_LIGHT_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1110";
  CONSTANT POT_LIGHT_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0111";
  CONSTANT POT_LIGHT_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";

  -- Cheese colors
  CONSTANT CHEESE_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1101";
  CONSTANT CHEESE_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";

  CONSTANT CHEESE_HI_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_HI_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_HI_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0110";

  -- Handle color (darker)
  CONSTANT HANDLE_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0110";
  CONSTANT HANDLE_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";
  CONSTANT HANDLE_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";

  CONSTANT PLATE_TOP_Y : unsigned(COORD_BW - 1 DOWNTO 0)
  := VS_DISPLAY_U - to_unsigned(PLATE_HEIGHT, COORD_BW);

END PACKAGE dsd_prj_pkg;