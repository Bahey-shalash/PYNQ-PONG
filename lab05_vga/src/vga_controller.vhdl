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
  -- Sync State signals
  SIGNAL HSxNEXT : std_logic;
  SIGNAL VSxNEXT : std_logic;

  --Color State signals
  SIGNAL REDxNEXT : std_logic_vector(COLOR_BW -1 DOWNTO 0);
  SIGNAL BLUExNEXT : std_logic_vector(COLOR_BW -1 DOWNTO 0);
  SIGNAL GREENxNEXT : std_logic_vector(COLOR_BW -1 DOWNTO 0);
  -- Counter for X Coordinate (Column / Pixel)
  SIGNAL CNTXxDP, CNTXxDN : unsigned(COORD_BW - 1 DOWNTO 0);
  -- Counter for Y Coordinate (Row)
  SIGNAL CNTYxDP, CNTYxDN : unsigned(COORD_BW - 1 DOWNTO 0);
  -- Boundary Constants for Y axis (Row)
  CONSTANT TOTALHEIGHT : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(VS_DISPLAY + VS_PULSE + VS_FRONT_PORCH + VS_BACK_PORCH, COORD_BW);
  CONSTANT ACTIVE_START_Y : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(VS_BACK_PORCH, COORD_BW);
  CONSTANT ACTIVE_END_Y : unsigned(COORD_BW - 1 DOWNTO 0) := TOTALHEIGHT - to_unsigned(VS_PULSE + VS_FRONT_PORCH, COORD_BW);
  --Boundary Constants for X axis (Column)
  CONSTANT TOTALWIDTH : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(HS_DISPLAY + HS_PULSE + HS_FRONT_PORCH + HS_BACK_PORCH, COORD_BW);
  CONSTANT ACTIVE_START_X : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(HS_BACK_PORCH, COORD_BW);
  CONSTANT ACTIVE_END_X : unsigned(COORD_BW - 1 DOWNTO 0) := TOTALWIDTH - to_unsigned(HS_PULSE + HS_FRONT_PORCH, COORD_BW);
   -- Horizontal sync window (X)
  CONSTANT HS_SYNC_START_X : unsigned(COORD_BW - 1 DOWNTO 0) :=
    to_unsigned(HS_DISPLAY + HS_FRONT_PORCH, COORD_BW);
  CONSTANT HS_SYNC_END_X   : unsigned(COORD_BW - 1 DOWNTO 0) :=
    to_unsigned(HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE, COORD_BW);  -- exclusive
  -- Vertical sync window (Y)
  CONSTANT VS_SYNC_START_Y : unsigned(COORD_BW - 1 DOWNTO 0) :=
    to_unsigned(VS_DISPLAY + VS_FRONT_PORCH, COORD_BW);
  CONSTANT VS_SYNC_END_Y   : unsigned(COORD_BW - 1 DOWNTO 0) :=
    to_unsigned(VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE, COORD_BW);  -- exclusive
  --=============================================================================
  -- ARCHITECTURE BEGIN
  --=============================================================================
BEGIN
  -- Clocked Process
  clock_process : PROCESS (ALL) IS
  BEGIN
    IF RSTxRI = '1' THEN
      CNTXxDP <= (OTHERS => '0');
      CNTYxDP <= (OTHERS => '0');
    ELSIF CLKxCI'event AND CLKxCI = '1' THEN
      CNTXxDP <= CNTXxDN;
      CNTYxDP <= CNTYxDN;
      -- COORDINATE OUTPUT
      XCoordxDO <= CNTXxDN;
      YCoordxDO <= CNTYxDN;
      -- RGB OUTPUT
      RedxSO <= REDxNEXT;
      BluexSO <= BLUExNEXT;
      GreenxSO <= GREENxNEXT;
      --SYNCING OUTPUTS
      HSxSO <= HSxNEXT;
      VSxSO <= VSxNEXT;
    END IF;
  END PROCESS clock_process;

  -- X Counter Logic
  CNTXxDN <= (OTHERS => '0') WHEN CNTXxDP = TOTALWIDTH-1 ELSE
    CNTXxDP + 1;
  -- Y Counter Logic
  CNTYxDN <= (OTHERS => '0') WHEN (CNTYxDP = TOTALHEIGHT-1 AND CNTXxDP = TOTALWIDTH-1) ELSE
    CNTYxDP + 1 WHEN CNTXxDP = TOTALWIDTH-1 ELSE
    CNTYxDP;

  -- Horizontal Sync Logic (active low)
  HSxNEXT <= HS_POLARITY
               WHEN (CNTXxDP >= HS_SYNC_START_X AND CNTXxDP < HS_SYNC_END_X)
               ELSE NOT HS_POLARITY;

  -- Vertical Sync Logic (active low)
  VSxNEXT <= VS_POLARITY
               WHEN (CNTYxDP >= VS_SYNC_START_Y AND CNTYxDP < VS_SYNC_END_Y)
               ELSE NOT VS_POLARITY;


  --RGB Output Logic
  REDxNEXT <= RedxSI WHEN ((CNTXxDP >= ACTIVE_START_X AND CNTXxDP < ACTIVE_END_X) AND (CNTYxDP >= ACTIVE_START_Y AND CNTYxDP < ACTIVE_END_Y)) ELSE
    (OTHERS => '0');

  BLUExNEXT <= BluexSI WHEN ((CNTXxDP >= ACTIVE_START_X AND CNTXxDP < ACTIVE_END_X) AND (CNTYxDP >= ACTIVE_START_Y AND CNTYxDP < ACTIVE_END_Y)) ELSE
    (OTHERS => '0');

  GREENxNEXT <= GreenxSI WHEN ((CNTXxDP >= ACTIVE_START_X AND CNTXxDP < ACTIVE_END_X) AND (CNTYxDP >= ACTIVE_START_Y AND CNTYxDP < ACTIVE_END_Y)) ELSE
    (OTHERS => '0');
END rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================
