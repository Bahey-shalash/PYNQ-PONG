--=============================================================================
-- @file vga_controller_top.vhdl
--============================================================================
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
-- vga_controller_top
--
-- @brief This file specifies the toplevel of a VGA controller
--
--=============================================================================

--=============================================================================
-- ENTITY DECLARATION FOR VGA_CONTROLLER_TOP
--=============================================================================
ENTITY vga_controller_top IS
  PORT (
    CLK125xCI : IN STD_LOGIC;
    RSTxRI : IN STD_LOGIC;

    -- Timing outputs
    HSxSO : OUT STD_LOGIC;
    VSxSO : OUT STD_LOGIC;

    -- Data/color output
    RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END vga_controller_top;

--=============================================================================
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE rtl OF vga_controller_top IS

  --=============================================================================
  -- SIGNAL (COMBINATIONAL) DECLARATIONS
  --=============================================================================;

  -- clk_wiz_0
  SIGNAL CLK75xC : STD_LOGIC;

  -- vga_controller
  SIGNAL RedxSI : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL GreenxSI : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL BluexSI : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

  SIGNAL XCoordxD : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL YCoordxD : unsigned(COORD_BW - 1 DOWNTO 0);

  --=============================================================================
  -- COMPONENT DECLARATIONS
  --=============================================================================
  COMPONENT clk_wiz_0 IS
    PORT (
      clk_out1 : OUT STD_LOGIC;
      reset : IN STD_LOGIC;
      locked : OUT STD_LOGIC;
      clk_in1 : IN STD_LOGIC
    );
  END COMPONENT clk_wiz_0;
  COMPONENT vga_controller IS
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
  END COMPONENT vga_controller;

  --=============================================================================
  -- ARCHITECTURE BEGIN
  --=============================================================================
BEGIN

  --=============================================================================
  -- COMPONENT INSTANTIATIONS
  --=============================================================================
  i_clk_wiz_0 : clk_wiz_0
  PORT MAP(
    clk_out1 => CLK75xC,
    reset => RSTxRI,
    locked => OPEN,
    clk_in1 => CLK125xCI
  );

  i_vga_controller : vga_controller
  PORT MAP(
    CLKxCI => CLK75xC,
    RSTxRI => RSTxRI,

    RedxSI => RedxSI,
    GreenxSI => GreenxSI,
    BluexSI => BluexSI,

    XCoordxDO => XCoordxD,
    YCoordxDO => YCoordxD,

    HSxSO => HSxSO,
    VSxSO => VSxSO,

    RedxSO => RedxSO,
    GreenxSO => GreenxSO,
    BluexSO => BluexSO
  );

  --=============================================================================
  -- COLOR LOGIC (BASE TEST)
  --=============================================================================

  -- All white
  --RedxSI <= "1111";
  --GreenxSI <= "1111";
  --BluexSI <= "1111";
  --=============================================================================
  -- COLOR LOGIC (OUR TEST 1)
  --=============================================================================
  --=============================================================================
  -- COLOR LOGIC (fancy test pattern)
  --  - Inside visible area:
  --      * Base: RGB gradients based on X/Y
  --      * White border (16 px thick)
  --      * Cyan crosshair at the center of the screen
  --=============================================================================
  COLOR_LOGIC : PROCESS (XCoordxD, YCoordxD)
  BEGIN
    -- Default: black
    RedxSI <= (OTHERS => '0');
    GreenxSI <= (OTHERS => '0');
    BluexSI <= (OTHERS => '0');

    -- Only draw inside the nominal visible area
    IF (XCoordxD < HS_DISPLAY_U) AND (YCoordxD < VS_DISPLAY_U) THEN

      -- Base smooth-ish gradient:
      --   Red   varies with X (coarse 4-bit)
      --   Green varies with Y
      --   Blue = X XOR Y slice for a nice pattern
      RedxSI <= STD_LOGIC_VECTOR(XCoordxD(9 DOWNTO 6)); -- 0..15
      GreenxSI <= STD_LOGIC_VECTOR(YCoordxD(9 DOWNTO 6)); -- 0..15
      BluexSI <= STD_LOGIC_VECTOR(XCoordxD(9 DOWNTO 6) XOR YCoordxD(9 DOWNTO 6)); -- 0..15

      -- --- Overlay 1: white border (16 pixels thick) ---
      IF (XCoordxD < to_unsigned(16, COORD_BW)) OR
        (XCoordxD >= HS_DISPLAY_U - to_unsigned(16, COORD_BW)) OR
        (YCoordxD < to_unsigned(16, COORD_BW)) OR
        (YCoordxD >= VS_DISPLAY_U - to_unsigned(16, COORD_BW)) THEN

        RedxSI <= (OTHERS => '1');
        GreenxSI <= (OTHERS => '1');
        BluexSI <= (OTHERS => '1');

        -- --- Overlay 2: cyan crosshair at screen center ---
      ELSIF (XCoordxD = to_unsigned(HS_DISPLAY / 2, COORD_BW)) OR
        (YCoordxD = to_unsigned(VS_DISPLAY / 2, COORD_BW)) THEN

        RedxSI <= (OTHERS => '0'); -- cyan: 0,1,1
        GreenxSI <= (OTHERS => '1');
        BluexSI <= (OTHERS => '1');
      END IF;

    END IF;
  END PROCESS;

END rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================