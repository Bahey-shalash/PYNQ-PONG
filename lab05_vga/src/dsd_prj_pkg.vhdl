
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
--=============================================================================

PACKAGE dsd_prj_pkg IS

  -- Bitwidths for screen coordinate and colors
  CONSTANT COLOR_BW : NATURAL := 4; -- Each colour LED is 4 bits
  CONSTANT COORD_BW : NATURAL := 12; -- 12 bits should accommodate any screen size we can consider

  -- Horizontal timing parameters
  CONSTANT HS_DISPLAY : NATURAL := 1024; -- Display width in pixels
  CONSTANT HS_FRONT_PORCH : NATURAL := 24; -- Horizontal sync front porch length in number of pixels (clock-cycles)
  CONSTANT HS_PULSE : NATURAL := 136; -- Horizontal sync pulse length in number of pixels (clock-cycles)
  CONSTANT HS_BACK_PORCH : NATURAL := 144; -- Horizontal sync back porch length in number of pixels (clock-cycles)
  CONSTANT HS_POLARITY : STD_LOGIC := '0'; -- Polarity indicates value of sync signal in sync period
  -- with negative polarity meaning active LOW.

  --REV Contants moved to dsd_prk_pkg file (readability and some constants are often reused) for HS and VS
  CONSTANT HS_TOTAL : NATURAL := HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE + HS_BACK_PORCH; -- Total display width in pixels
  CONSTANT VS_TOTAL : NATURAL := VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE + VS_BACK_PORCH; -- Total display width in pixels
  -- Sync start/end (inclusive start, exclusive end)
  CONSTANT HS_SYNC_START : NATURAL := HS_DISPLAY + HS_FRONT_PORCH;
  CONSTANT HS_SYNC_END : NATURAL := HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE;

  CONSTANT VS_SYNC_START : NATURAL := VS_DISPLAY + VS_FRONT_PORCH;
  CONSTANT VS_SYNC_END : NATURAL := VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE;

  -- Unsigned versions for direct comparison
  CONSTANT HS_TOTAL_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(HS_TOTAL, COORD_BW);
  CONSTANT VS_TOTAL_U : unsigned(COORD_BW - 1 DOWNTO 0)
  := to_unsigned(VS_TOTAL, COORD_BW);
  CONSTANT HS_SYNC_START_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(HS_SYNC_START, COORD_BW);
  CONSTANT HS_SYNC_END_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(HS_SYNC_END, COORD_BW);

  CONSTANT VS_SYNC_START_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(VS_SYNC_START, COORD_BW);
  CONSTANT VS_SYNC_END_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(VS_SYNC_END, COORD_BW);

  CONSTANT HS_DISPLAY_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(HS_DISPLAY, COORD_BW);
  CONSTANT VS_DISPLAY_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(VS_DISPLAY, COORD_BW);

  -- Vertical timing parameters
  CONSTANT VS_DISPLAY : NATURAL := 768; -- Display height in pixels
  CONSTANT VS_FRONT_PORCH : NATURAL := 3; -- Vertical sync front porch length in number of horizontal lines
  CONSTANT VS_PULSE : NATURAL := 6; -- Vertical sync pulse length in number of horizontal lines
  CONSTANT VS_BACK_PORCH : NATURAL := 29; -- Vertical sync back porch length in number of horizontal lines
  CONSTANT VS_POLARITY : STD_LOGIC := '0'; -- Vertical sync polarity
  CONSTANT VS_TOTAL : NATURAL := VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE + VS_BACK_PORCH; -- Total display width in pixels
END PACKAGE dsd_prj_pkg;