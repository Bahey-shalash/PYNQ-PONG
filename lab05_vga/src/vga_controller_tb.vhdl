--=============================================================================
-- @file vga_controller_tb.vhdl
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
-- vga_controller_tb
--
-- @brief This file specifies the testbench of the VGA controller
--
-- We verify the following:
--  * The width of the sync pulses
--  * The length of the horizontal line
--  * The duration of a frame
--
-- Note that until the first verticalical sync is observed, the measured length is
-- most likely not correct (but this is okay!).
--
-- We verify based on the number of clock cycles, but we also print the expected
-- and observed time in nanoseconds.
--
-- The testbench contains golden values.
--
-- For the timing parameters, see http://tinyvga.com/vga-timing/1024x768@70Hz
-- As these parameters use a negative polarity for the sync signals, we count the
-- duration from the falling-edge of the sync signals to their rising-edge
--=============================================================================

--=============================================================================
-- ENTITY DECLARATION FOR VGA_CONTROLLER_TB
--=============================================================================
ENTITY vga_controller_tb IS
END ENTITY vga_controller_tb;

--=============================================================================
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE tb OF vga_controller_tb IS

  --=============================================================================
  -- TYPE AND CONSTANT DECLARATIONS
  --=============================================================================
  CONSTANT CLK_HIGH : TIME := 6.667 ns; -- Clock is 75 MHz, approximate with 6.667 ns, 74.996 MHz
  CONSTANT CLK_LOW : TIME := 6.667 ns;
  CONSTANT CLK_PER : TIME := CLK_LOW + CLK_HIGH;
  CONSTANT CLK_STIM : TIME := 1 ns;

  CONSTANT FRAME_WIDTH : INTEGER := HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE + HS_BACK_PORCH; -- See http://tinyvga.com/vga-timing/1024x768@70Hz
  CONSTANT FRAME_HEIGHT : INTEGER := (VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE + VS_BACK_PORCH) * FRAME_WIDTH;

  --=============================================================================
  -- SIGNAL DECLARATIONS
  --=============================================================================

  SIGNAL CLKxCI : STD_LOGIC := '0';
  SIGNAL RSTxRI : STD_LOGIC := '1';

  SIGNAL XCoordxDO : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL YCoordxDO : unsigned(COORD_BW - 1 DOWNTO 0);

  SIGNAL HSxSO : STD_LOGIC;
  SIGNAL VSxSO : STD_LOGIC;

  SIGNAL RedxSO : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL GreenxSO : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL BluexSO : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

  --=============================================================================
  -- COMPONENT DECLARATIONS
  --=============================================================================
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
  -------------------------------------------------------------------------------
  -- The design under test
  -------------------------------------------------------------------------------
  dut : vga_controller
  PORT MAP(
    CLKxCI => CLKxCI,
    RSTxRI => RSTxRI,

    RedxSI => "1111",
    GreenxSI => "1111",
    BluexSI => "1111",

    HSxSO => HSxSO,
    VSxSO => VSxSO,

    XCoordxDO => XCoordxDO,
    YCoordxDO => YCoordxDO,

    RedxSO => RedxSO,
    GreenxSO => GreenxSO,
    BluexSO => BluexSO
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
  -- HSYNC VERIFICATION PROCESSS
  -- Verifies the length of the pulse and line
  --=============================================================================
  p_verify_hsync : PROCESS IS

    VARIABLE ClockCNT : INTEGER := 0; -- Number of clock cycles

    VARIABLE HSPrev : STD_LOGIC := '0'; -- Previous value of HSxSO

    VARIABLE HSyncCCHighPrev : INTEGER := 0; -- Cycle where output went high
    VARIABLE HSyncCCLow : INTEGER := 0; -- Cycle where output went low

    VARIABLE HSyncPulseWidthCC : INTEGER := 0; -- Horizontal sync pulse width in clock cycles
    VARIABLE HLineWidthCC : INTEGER := 0; -- Horizontal line width in clock cycles

    VARIABLE HSyncPulseWidthSec : TIME := 0 ns; -- Horizontal sync pulse width in seconds
    VARIABLE HLineWidthSec : TIME := 0 ns; -- Horizontal line width in seconds

    VARIABLE HSyncPulseWidthCCGOLDEN : INTEGER := HS_PULSE; -- 136, See http://tinyvga.com/vga-timing/1024x768@70Hz
    VARIABLE HLineWidthCCGOLDEN : INTEGER := FRAME_WIDTH; -- 1328

    -- 136/(75 MHz)*1ns = 1813.333333 ns but simulation time resolution too low, so we get 136*(2*6.667 ns) = 1813.424 ns
    -- 1328/(75 MHz)*1ns = 17706.666666667 ns but simulation time resolution too low, so we get 1328*(2*6.667 ns) = 17707.552 ns
    VARIABLE HSyncPulseWidthSecGOLDEN : TIME := 1813.424 ns;
    VARIABLE HLineWidthSecGOLDEN : TIME := 17707.552 ns;

    VARIABLE HSyncPulseWidthNumErrors : INTEGER := 0; -- Number of errors for horizontal sync pulse widths
    VARIABLE HLineWidthNumErrors : INTEGER := 0; -- Number of errors for horizontal line widths

    VARIABLE HSyncPulseWidthNumCorrect : INTEGER := 0; -- Number of correct horizontal sync pulse widths
    VARIABLE HLineWidthNumCorrect : INTEGER := 0; -- Number of correct horizontal line widths

  BEGIN

    WAIT UNTIL CLKxCI'event AND CLKxCI = '1' AND RSTxRI = '0';
    WAIT FOR CLK_STIM;

    WHILE now < 50 ms LOOP

      HSPrev := HSxSO;

      -- Save prev pulse and wait 1 CC, then check if falling/rising edges since last cycle
      WAIT UNTIL CLKxCI'event AND CLKxCI = '1';
      ClockCNT := ClockCNT + 1;
      WAIT FOR CLK_STIM;

      -- Falling edge of HSxSO
      IF HSxSO = '0' AND HSPrev = '1' THEN
        HSyncCCLow := ClockCNT;
      END IF;

      -- Rising edge of HSxSO
      IF HSxSO = '1' AND HSPrev = '0' THEN

        HSyncPulseWidthCC := ClockCNT - HSyncCCLow; -- Polarity is negative so pulse width is from falling edge to rising edge
        HLineWidthCC := ClockCNT - HSyncCCHighPrev; -- For line width, count from the rising edge to the rising edge of sync
        HSyncPulseWidthSec := HSyncPulseWidthCC * CLK_PER;
        HLineWidthSec := HLineWidthCC * CLK_PER;

        HSyncCCHighPrev := ClockCNT;

        -- Error checking
        IF HSyncPulseWidthCC /= HSyncPulseWidthCCGOLDEN THEN
          REPORT
            lf & "Horizontal sync pulse width is " & INTEGER'image(HSyncPulseWidthCC) & " CC, expected " & INTEGER'image(HSyncPulseWidthCCGOLDEN) &
            lf & "Horizontal sync pulse width is " & TIME'image(HSyncPulseWidthSec) & ", expected (approx) " & TIME'image(HSyncPulseWidthSecGOLDEN) &
            lf
            SEVERITY warning;
          HSyncPulseWidthNumErrors := HSyncPulseWidthNumErrors + 1;

        ELSE
          HSyncPulseWidthNumCorrect := HSyncPulseWidthNumCorrect + 1;
        END IF;

        IF HLineWidthCC /= HLineWidthCCGOLDEN THEN
          REPORT
            lf & "Horizontal line width is " & INTEGER'image(HLineWidthCC) & " CC, expected " & INTEGER'image(HLineWidthCCGOLDEN) &
            lf & "Horizontal line width is " & TIME'image(HLineWidthSec) & ", expected (approx) " & TIME'image(HLineWidthSecGOLDEN) &
            lf
            SEVERITY warning;
          HLineWidthNumErrors := HLineWidthNumErrors + 1;

        ELSE
          HLineWidthNumCorrect := HLineWidthNumCorrect + 1;
        END IF;
      END IF;
    END LOOP;

    REPORT
      lf & "********************************************************************" &
      lf & "HORIZONTAL SYNC CHECK COMPLETE" &
      lf & "    Got " & INTEGER'image(HSyncPulseWidthNumErrors) & " errors for horizontal pulse width (1 is okay initially)" &
      lf & "    Got " & INTEGER'image(HLineWidthNumErrors) & " errors for horizontal line width (1 is okay initially)" &
      lf & "    Got " & INTEGER'image(HSyncPulseWidthNumCorrect) & " correct for horizontal pulse width" &
      lf & "    Got " & INTEGER'image(HLineWidthNumCorrect) & " correct for horizontal line width" &
      lf & "********************************************************************" &
      lf;

    WAIT FOR 1 ms;
    stop(0);

  END PROCESS p_verify_hsync;

  --=============================================================================
  -- VSYNC VERIFICATION PROCESSS
  -- Verifies the length of the pulse and frame
  --=============================================================================
  p_verify_vsync : PROCESS IS

    VARIABLE ClockCNT : INTEGER := 0;

    VARIABLE VSPrev : STD_LOGIC := '0';

    VARIABLE VSyncCCHighPrev : INTEGER := 0;
    VARIABLE VSyncCCLow : INTEGER := 0;

    VARIABLE VSyncPulseWidthCC : INTEGER := 0;
    VARIABLE VFrameWidthCC : INTEGER := 0;

    VARIABLE VSyncPulseWidthSec : TIME := 0 ns;
    VARIABLE VFrameWidthSec : TIME := 0 ns;

    VARIABLE VSyncPulseWidthCCGOLDEN : INTEGER := VS_PULSE * FRAME_WIDTH; -- 7968 See http://tinyvga.com/vga-timing/1024x768@70Hz
    VARIABLE VFrameWidthCCGOLDEN : INTEGER := FRAME_HEIGHT; -- 1070368

    -- 7968/(75 MHz)*1ns = 106240 ns but simulation time resolution too low, so we get 7968*(2*6.667) = 106245.312 ns
    -- 1070368/(75 MHz)*1ns = 14271573.333333 ns but simulation time resolution too low, so we get 1070368*(2*6.667 ns) = 14272286.912 ns
    VARIABLE VSyncPulseWidthSecGOLDEN : TIME := 106245.312 ns;
    VARIABLE VFrameWidthSecGOLDEN : TIME := 14272286.912 ns;

    VARIABLE VSyncPulseWidthNumErrors : INTEGER := 0;
    VARIABLE VFrameWidthNumErrors : INTEGER := 0;

    VARIABLE VSyncPulseWidthNumCorrect : INTEGER := 0;
    VARIABLE VFrameWidthNumCorrect : INTEGER := 0;

  BEGIN

    WAIT UNTIL CLKxCI'event AND CLKxCI = '1' AND RSTxRI = '0';
    WAIT FOR CLK_STIM;

    WHILE now < 50 ms LOOP

      VSPrev := VSxSO;

      -- Save prev pulse and wait 1 CC, then check if falling/rising edges since last cycle
      WAIT UNTIL CLKxCI'event AND CLKxCI = '1';
      ClockCNT := ClockCNT + 1;
      WAIT FOR CLK_STIM;

      -- Falling edge of VSxSO
      IF VSxSO = '0' AND VSPrev = '1' THEN
        VSyncCCLow := ClockCNT;
      END IF;

      -- Rising edge of VSxSO
      IF VSxSO = '1' AND VSPrev = '0' THEN

        VSyncPulseWidthCC := ClockCNT - VSyncCCLow; -- Polarity is negative so pulse width is from falling edge to rising edge
        VFrameWidthCC := ClockCNT - VSyncCCHighPrev; -- For frame width, count from the rising edge to the rising edge of sync
        VSyncPulseWidthSec := VSyncPulseWidthCC * CLK_PER;
        VFrameWidthSec := VFrameWidthCC * CLK_PER;

        VSyncCCHighPrev := ClockCNT;

        -- Error checking
        IF VSyncPulseWidthCC /= VSyncPulseWidthCCGOLDEN THEN
          REPORT
            lf & "Vertical sync pulse width is " & INTEGER'image(VSyncPulseWidthCC) & " CC, expected " & INTEGER'image(VSyncPulseWidthCCGOLDEN) &
            lf & "Vertical sync pulse width is " & TIME'image(VSyncPulseWidthSec) & ", expected (approx) " & TIME'image(VSyncPulseWidthSecGOLDEN) &
            lf
            SEVERITY warning;
          VSyncPulseWidthNumErrors := VSyncPulseWidthNumErrors + 1;

        ELSE
          VSyncPulseWidthNumCorrect := VSyncPulseWidthNumCorrect + 1;
        END IF;

        IF VFrameWidthCC /= VFrameWidthCCGOLDEN THEN
          REPORT
            lf & "Vertical frame width is " & INTEGER'image(VFrameWidthCC) & " CC, expected " & INTEGER'image(VFrameWidthCCGOLDEN) &
            lf & "Vertical frame width is " & TIME'image(VFrameWidthSec) & ", expected (approx) " & TIME'image(VFrameWidthSecGOLDEN) &
            lf
            SEVERITY warning;
          VFrameWidthNumErrors := VFrameWidthNumErrors + 1;

        ELSE
          VFrameWidthNumCorrect := VFrameWidthNumCorrect + 1;
        END IF;
      END IF;
    END LOOP;

    REPORT
      lf & "********************************************************************" &
      lf & "VERTICAL SYNC CHECK COMPLETE" &
      lf & "    Got " & INTEGER'image(VSyncPulseWidthNumErrors) & " errors for vertical pulse width (1 is okay initially)" &
      lf & "    Got " & INTEGER'image(VFrameWidthNumErrors) & " errors for vertical frame width (1 is okay initially)" &
      lf & "    Got " & INTEGER'image(VSyncPulseWidthNumCorrect) & " correct for vertical pulse width" &
      lf & "    Got " & INTEGER'image(VFrameWidthNumCorrect) & " correct for vertical frame width" &
      lf & "********************************************************************" &
      lf;

    WAIT FOR 1 ms;
    stop(0);

  END PROCESS p_verify_vsync;

END ARCHITECTURE tb;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================