--=============================================================================
-- @file mandelbrot_tb.vhdl
--=============================================================================
-- Standard library
LIBRARY ieee;
LIBRARY std;
-- Standard packages
USE std.env.ALL;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
-- Packages
LIBRARY work;
USE work.dsd_prj_pkg.ALL;

--=============================================================================
--
-- mandelbrot_tb
--
-- @brief This file specifies the testbench of the mandelbrot block
--
--=============================================================================

--=============================================================================
-- ENTITY DECLARATION FOR MANDELBROT_TB
--=============================================================================
ENTITY mandelbrot_tb IS
END ENTITY mandelbrot_tb;

--=============================================================================
-- ARCHITECTURE DECLARATION
--===========================================================================
ARCHITECTURE rtl OF mandelbrot_tb IS

  --=============================================================================
  -- TYPE AND CONSTANT DECLARATIONS
  --=============================================================================

  TYPE int_file IS FILE OF INTEGER;

  CONSTANT CLK_HIGH : TIME := 4 ns;
  CONSTANT CLK_LOW : TIME := 4 ns;
  CONSTANT CLK_PER : TIME := CLK_LOW + CLK_HIGH;
  CONSTANT CLK_STIM : TIME := 1 ns;

  --=============================================================================
  -- SIGNAL DECLARATIONS
  --=============================================================================

  SIGNAL CLKxCI : STD_LOGIC := '0';
  SIGNAL RSTxRI : STD_LOGIC := '1';

  SIGNAL WExS : STD_LOGIC;
  SIGNAL XxD : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL YxD : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL ITERxD : unsigned(MEM_DATA_BW - 1 DOWNTO 0);

  --=============================================================================
  -- COMPONENT DECLARATIONS
  --=============================================================================
  COMPONENT mandelbrot IS
    PORT (
      CLKxCI : IN STD_LOGIC;
      RSTxRI : IN STD_LOGIC;

      WExSO : OUT STD_LOGIC;
      XxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);
      YxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);
      ITERxDO : OUT unsigned(MEM_DATA_BW - 1 DOWNTO 0)
    );
  END COMPONENT mandelbrot;

  --=============================================================================
  -- ARCHITECTURE BEGIN
  --=============================================================================
BEGIN

  --=============================================================================
  -- COMPONENT INSTANTIATIONS
  --=============================================================================
  -------------------------------------------------------------------------------
  -- The design under test
  -------------------------------------------------------------------------------
  dut : mandelbrot
  PORT MAP(
    CLKxCI => CLKxCI,
    RSTxRI => RSTxRI,

    WExSO => WExS,
    XxDO => XxD,
    YxDO => YxD,
    ITERxDO => ITERxD
  );

  --=============================================================================
  -- CLOCK PROCESS
  -- Process for generating the clock signal
  --=============================================================================
  p_clock : PROCESS IS
  BEGIN
    CLKxCI <= '0';
    WAIT FOR CLK_LOW;
    CLKxCI <= '1';
    WAIT FOR CLK_HIGH;
  END PROCESS p_clock;

  --=============================================================================
  -- RESET PROCESS
  -- Process for generating initial reset
  --=============================================================================
  p_reset : PROCESS IS
  BEGIN
    RSTxRI <= '1';
    WAIT UNTIL CLKxCI'event AND CLKxCI = '1'; -- Align to clock
    WAIT FOR (2 * CLK_PER + CLK_STIM);
    RSTxRI <= '0';
    WAIT;
  END PROCESS p_reset;

  --=============================================================================
  -- IMAGE SAMPLING PROCESSS
  -- Reads out the generated image
  --=============================================================================
  p_write : PROCESS IS
    FILE img_data_file : int_file OPEN write_mode IS "ImgDataFile";
    VARIABLE pixel_count : INTEGER := 0;
  BEGIN
    WAIT UNTIL CLKxCI'event AND CLKxCI = '1' AND RSTxRI = '0';

    L1 : LOOP
      EXIT L1 WHEN (XxD = HS_DISPLAY - 1 AND YxD = VS_DISPLAY - 1);

      WAIT UNTIL CLKxCI'event AND CLKxCI = '1' AND WExS = '1';
      pixel_count := pixel_count + 1;
      WRITE(img_data_file, to_integer(ITERxD));

    END LOOP;

    file_close(img_data_file);
    REPORT "Completed Writing Image File";
    REPORT "Mandelbrot created " & INTEGER'image(pixel_count) & " pixel values. Expected " & INTEGER'image(HS_DISPLAY * VS_DISPLAY);
    stop(0);
  END PROCESS p_write;

END ARCHITECTURE rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================