--=============================================================================
-- @file dsd_prj_pkg.vhdl
--=============================================================================
-- Standard library
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

--=============================================================================
--
-- dsd_prj_pkg
--
-- @brief This file specifies the parameters used for the VGA controller,
--        pong and mandelbrot circuits.
--
-- The parameters are given here:
--   http://tinyvga.com/vga-timing/1024x768@70Hz
-- with a more elaborate explanation at:
--   https://projectf.io/posts/video-timings-vga-720p-1080p/
--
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
  CONSTANT HS_POLARITY : STD_LOGIC := '0'; -- Negative polarity ? active LOW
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
  CONSTANT BALL_WIDTH : NATURAL := 10;
  CONSTANT BALL_HEIGHT : NATURAL := 10;
  CONSTANT BALL_STEP_X : NATURAL := 2;
  CONSTANT BALL_STEP_Y : NATURAL := 2;
  CONSTANT PLATE_WIDTH : NATURAL := 70;
  CONSTANT PLATE_HEIGHT : NATURAL := 10;
  CONSTANT PLATE_STEP_X : NATURAL := 10;

END PACKAGE dsd_prj_pkg;