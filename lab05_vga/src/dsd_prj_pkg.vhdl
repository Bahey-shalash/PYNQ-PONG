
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

  -- Vertical timing parameters
  CONSTANT VS_DISPLAY : NATURAL := 768; -- Display height in pixels
  CONSTANT VS_FRONT_PORCH : NATURAL := 3; -- Vertical sync front porch length in number of horizontal lines
  CONSTANT VS_PULSE : NATURAL := 6; -- Vertical sync pulse length in number of horizontal lines
  CONSTANT VS_BACK_PORCH : NATURAL := 29; -- Vertical sync back porch length in number of horizontal lines
  CONSTANT VS_POLARITY : STD_LOGIC := '0'; -- Vertical sync polarity

END PACKAGE dsd_prj_pkg;