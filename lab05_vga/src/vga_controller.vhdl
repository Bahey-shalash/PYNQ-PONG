--=============================================================================
-- @file vga_controller.vhdl
--=============================================================================
-- Standard library
LIBRARY ieee;
-- Standard packages
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
-- Packages
LIBRARY work;
USE work.dsd_prj_pkg.ALL;

--=============================================================================
--
-- vga_controller
--
-- @brief This file specifies a VGA controller circuit
--
--=============================================================================

--=============================================================================
-- ENTITY DECLARATION FOR VGA_CONTROLLER
--=============================================================================
ENTITY vga_controller IS
  PORT (
    CLKxCI : IN STD_LOGIC;
    RSTxRI : IN STD_LOGIC;

    -- Data/color input
    RedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

    -- Coordinate output
    XCoordxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);
    YCoordxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);

    -- Timing output
    HSxSO : OUT STD_LOGIC;
    VSxSO : OUT STD_LOGIC;

    -- Data/color output
    RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END vga_controller;

--=============================================================================
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE rtl OF vga_controller IS
  -- Counter for X Coordinate (Column / Pixel)
  SIGNAL CNTXxDP, CNTXxDN : unsigned(COORD_BW - 1 DOWNTO 0);
  -- Counter for Y Coordinate (Row)
  SIGNAL CNTYxDP, CNTYxDN : unsigned(COORD_BW - 1 DOWNTO 0);
  -- Boundary Constants for Y axis (Row)
  CONSTANT TOPTHRSROW : NATURAL := VS_PULSE + VS_FRONT_PORCH; -- (Row 9)
  CONSTANT BOTTTOMTHRSROW : NATURAL := VS_DISPLAY - VS_BACK_PORCH; -- (Row 738)
  --Boundary Constants for X axis (Column)
  CONSTANT TOPTHRSCOL : NATURAL := HS_PULSE + HS_FRONT_PORCH; -- (Col 160)
  CONSTANT BOTTTOMTHRSCOL : NATURAL := HS_DISPLAY - HS_BACK_PORCH; -- (Col 880)

  --=============================================================================
  -- ARCHITECTURE BEGIN
  --=============================================================================
BEGIN



  -- TODO: Implement your own code here

END rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================