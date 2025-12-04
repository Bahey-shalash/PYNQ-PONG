--=============================================================================
-- @file mandelbrot.vhdl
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
-- mandelbrot
--
-- @brief This file specifies a basic circuit for mandelbrot
--
--=============================================================================

--=============================================================================
-- ENTITY DECLARATION FOR MANDELBROT
--=============================================================================
ENTITY mandelbrot IS
  PORT (
    CLKxCI : IN STD_LOGIC;
    RSTxRI : IN STD_LOGIC;

    WExSO : OUT STD_LOGIC;
    XxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);
    YxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);
    ITERxDO : OUT unsigned(MEM_DATA_BW - 1 DOWNTO 0)
  );
END ENTITY mandelbrot;

--=============================================================================
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE rtl OF mandelbrot IS

  -- TODO: Implement your own code here

  --=============================================================================
  -- ARCHITECTURE BEGIN
  --=============================================================================
BEGIN

  -- TODO: Implement your own code here

END ARCHITECTURE rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================