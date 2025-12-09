
--=============================================================================
-- @file dsd_prj_pkg.vhdl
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
  CONSTANT BROC_TILES_W : NATURAL := 7;
  CONSTANT BROC_TILES_H : NATURAL := 7;

  CONSTANT BALL_WIDTH : NATURAL := BROC_TILES_W * TILE_SIZE; -- 28
  CONSTANT BALL_HEIGHT : NATURAL := BROC_TILES_H * TILE_SIZE; -- 28
  --CONSTANT BALL_WIDTH : NATURAL := 10;
  --CONSTANT BALL_HEIGHT : NATURAL := 10;
  CONSTANT BALL_STEP_X : NATURAL := 2;
  CONSTANT BALL_STEP_Y : NATURAL := 2;

  CONSTANT PLATE_WIDTH : NATURAL := 112; -- was 70
  CONSTANT PLATE_HEIGHT : NATURAL := 48; -- was 10
  CONSTANT PLATE_STEP_X : NATURAL := 10;

  -- Y position (in screen coordinates) where the ball should "hit" the caquelon
  -- We take the top of the cheese/body: one TILE below the top of the sprite.
  CONSTANT PLATE_COLLISION_Y : NATURAL := VS_DISPLAY - PLATE_HEIGHT + TILE_SIZE;
  -------------------------------------------------------------------------------
  -- Broccoli sprite palette (simple 4-bit RGB constants)
  -- Index 0 = transparent (do not draw)
  -------------------------------------------------------------------------------

  -- DARK GREEN
  CONSTANT BROC_R1 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";
  CONSTANT BROC_G1 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0110";
  CONSTANT BROC_B1 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";

  -- MEDIUM GREEN
  CONSTANT BROC_R2 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";
  CONSTANT BROC_G2 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1000";
  CONSTANT BROC_B2 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";

  -- LIGHT GREEN (outer leaves)
  CONSTANT BROC_R3 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";
  CONSTANT BROC_G3 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT BROC_B3 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";

  -- STEM COLOR (yellow-green)
  CONSTANT BROC_R4 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";
  CONSTANT BROC_G4 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT BROC_B4 : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";
  -------------------------------------------------------------------------------
  -- Lab 8 parameters
  -------------------------------------------------------------------------------

  -- Mandelbrot parameters
  -- Use QNi.Nf notation, with Ni being number of integer bits WITH sign and Nf number of fractional bits
  -- Use UQNi.Nf notation for unsigned, with Ni being just the number of integer bits WITHOUT sign
  CONSTANT N_INT : NATURAL := 3; -- # Integer bits (plus sign-bit)
  CONSTANT N_FRAC : NATURAL := 15; -- # Fractional bits
  CONSTANT N_BITS : NATURAL := N_INT + N_FRAC;

  CONSTANT ITER_LIM : NATURAL := 2 ** (2 + N_FRAC); -- Represents 2^2 in UQ3.15 (100.000000000000000)
  CONSTANT MAX_ITER : NATURAL := 100; -- Maximum iteration bumber before stopping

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

END PACKAGE dsd_prj_pkg;