--=============================================================================
-- @file vga_controller_top.vhdl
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

  -- blk_mem_gen_0
  SIGNAL WrAddrAxD : STD_LOGIC_VECTOR(MEM_ADDR_BW - 1 DOWNTO 0);
  SIGNAL RdAddrBxD : STD_LOGIC_VECTOR(MEM_ADDR_BW - 1 DOWNTO 0);
  SIGNAL ENAxS : STD_LOGIC;
  SIGNAL WEAxS : STD_LOGIC_VECTOR(0 DOWNTO 0);
  SIGNAL ENBxS : STD_LOGIC;
  SIGNAL DINAxD : STD_LOGIC_VECTOR(MEM_DATA_BW - 1 DOWNTO 0);
  SIGNAL DOUTBxD : STD_LOGIC_VECTOR(MEM_DATA_BW - 1 DOWNTO 0);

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

  COMPONENT blk_mem_gen_0
    PORT (
      clka : IN STD_LOGIC;
      ena : IN STD_LOGIC;
      wea : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
      addra : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
      dina : IN STD_LOGIC_VECTOR(11 DOWNTO 0);

      clkb : IN STD_LOGIC;
      enb : IN STD_LOGIC;
      addrb : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
      doutb : OUT STD_LOGIC_VECTOR(11 DOWNTO 0)
    );
  END COMPONENT;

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

  i_blk_mem_gen_0 : blk_mem_gen_0
  PORT MAP(
    clka => CLK75xC,
    ena => ENAxS,
    wea => WEAxS,
    addra => WrAddrAxD,
    dina => DINAxD,

    clkb => CLK75xC,
    enb => ENBxS,
    addrb => RdAddrBxD,
    doutb => DOUTBxD
  );

  i_vga_controller : vga_controller
  PORT MAP(
    CLKxCI => CLK75xC,
    RSTxRI => RSTxRI,

    RedxSI => RedxSI,
    GreenxSI => GreenxSI,
    BluexSI => BluexSI,

    HSxSO => HSxSO,
    VSxSO => VSxSO,

    XCoordxDO => XCoordxD,
    YCoordxDO => YCoordxD,

    RedxSO => RedxSO,
    GreenxSO => GreenxSO,
    BluexSO => BluexSO
  );

  --=============================================================================
  -- SIGNAL MAPPING
  --=============================================================================

  ENAxS <= '0';
  ENBxS <= '1';
  WEAxS <= "0";
  WrAddrAxD <= (OTHERS => '0');
  DINAxD <= (OTHERS => '0');
  RdAddrBxD <= STD_LOGIC_VECTOR(
    resize(XCoordxD(COORD_BW - 1 DOWNTO 2), MEM_ADDR_BW) +
    shift_left(resize(YCoordxD(COORD_BW - 1 DOWNTO 2), MEM_ADDR_BW), 8)
    );
  RedxSI <= DOUTBxD(3 * COLOR_BW - 1 DOWNTO 2 * COLOR_BW);
  GreenxSI <= DOUTBxD(2 * COLOR_BW - 1 DOWNTO 1 * COLOR_BW);
  BluexSI <= DOUTBxD(1 * COLOR_BW - 1 DOWNTO 0 * COLOR_BW);

END rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================