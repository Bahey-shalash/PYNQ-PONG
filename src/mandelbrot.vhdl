--=============================================================================
-- File: mandelbrot.vhdl
--=============================================================================
-- Entity:      mandelbrot
-- Description: Mandelbrot fractal set generator for background rendering.
--              Iteratively computes z = z^2 + c for each pixel on the complex
--              plane using Q3.15 fixed-point arithmetic. Outputs pixel
--              coordinates and iteration count to be stored in framebuffer.
--              Scans the entire 1024x768 display area in raster order.
--
-- Ports:
--   Inputs:
--     CLKxCI          : 75 MHz system clock
--     RSTxRI          : Active-high synchronous reset
--   Outputs:
--     WExSO           : Write enable (HIGH for 1 cycle when pixel is ready)
--     XxDO[11:0]      : Current pixel X coordinate (0 to 1023)
--     YxDO[11:0]      : Current pixel Y coordinate (0 to 767)
--     ITERxDO[11:0]   : Iteration count (0 to 256, used as color index)
--
-- FSM States:
--   INIT_PIXEL  : Load initial z = c for current pixel
--   ITERATE     : Compute z = z^2 + c until escape or max iterations
--   OUTPUT_PIXEL: Assert WExSO and advance to next pixel
--
-- Algorithm:
--   Complex plane mapping: c_re = -2 + x*(3/1024), c_im = -1 + y*(15/8/768)
--   Escape condition: |z|^2 >= 4 or iterations >= 256
--   Fixed-point format: Q3.15 (3 integer bits + 15 fractional bits)
--
-- Architecture: FSM-based iterative computation
-- Clock Domain: CLK75 (75 MHz)
-- Dependencies: dsd_prj_pkg (N_INT, N_FRAC, C_RE_0, C_IM_0, etc.)
--
-- Authors:     Bahey Shalash, Hugo Svolgaard
-- Course:      Digital System Design (DSD) - EPFL
-- Version:     1.0
-- Date:        2025-12-13
--=============================================================================
-- Standard library
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
-- Packages
LIBRARY work;
USE work.dsd_prj_pkg.ALL;



--=============================================================================
-- ENTITY DECLARATION FOR MANDELBROT GENERATION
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
-- ARCHITECTURE
--=============================================================================
ARCHITECTURE rtl OF mandelbrot IS

  -----------------------------------------------------------------------------
  -- FSM states
  -----------------------------------------------------------------------------
  TYPE MandelbrotFSM IS (INIT_PIXEL, ITERATE, OUTPUT_PIXEL);
  SIGNAL MandelSTATExDP, MandelSTATExDN : MandelbrotFSM;

  -----------------------------------------------------------------------------
  -- Pixel counters (screen coordinates)
  -----------------------------------------------------------------------------
  SIGNAL XPixxDP, XPixxDN : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL YPixxDP, YPixxDN : unsigned(COORD_BW - 1 DOWNTO 0);

  -----------------------------------------------------------------------------
  -- c = c_r + j c_i counters (complex plane, QN format)
  -----------------------------------------------------------------------------
  SIGNAL C_RE_xDP, C_RE_xDN : signed(N_BITS - 1 DOWNTO 0);
  SIGNAL C_IM_xDP, C_IM_xDN : signed(N_BITS - 1 DOWNTO 0);

  -----------------------------------------------------------------------------
  -- z = z_r + j z_i registers (same Q format as c)
  -----------------------------------------------------------------------------
  SIGNAL Z_RE_xDP, Z_RE_xDN : signed(N_BITS - 1 DOWNTO 0);
  SIGNAL Z_IM_xDP, Z_IM_xDN : signed(N_BITS - 1 DOWNTO 0);

  -----------------------------------------------------------------------------
  -- Iteration counter (0 .. MAX_ITER)
  -----------------------------------------------------------------------------
  SIGNAL ITERxDP, ITERxDN : unsigned(MEM_DATA_BW - 1 DOWNTO 0);

  -----------------------------------------------------------------------------
  -- Intermediate math signals
  -----------------------------------------------------------------------------
  -- Products are 2*N_BITS wide
  SIGNAL Z_RE_sqxS : signed(2 * N_BITS - 1 DOWNTO 0);
  SIGNAL Z_IM_sqxS : signed(2 * N_BITS - 1 DOWNTO 0);
  SIGNAL Z_RE_IM_prodxS : signed(2 * N_BITS - 1 DOWNTO 0);

  -- |z|^2 intermediate (same width as products)
  SIGNAL MagSq_sumxS : signed(2 * N_BITS - 1 DOWNTO 0);
  SIGNAL MagSq_QxS : unsigned(2 * N_BITS - 1 DOWNTO 0);

  -- Next z values in Q format
  SIGNAL Z_RE_next_tmpxS : signed(N_BITS - 1 DOWNTO 0);
  SIGNAL Z_IM_next_tmpxS : signed(N_BITS - 1 DOWNTO 0);
  SIGNAL Z_RE_nextxS : signed(N_BITS - 1 DOWNTO 0);
  SIGNAL Z_IM_nextxS : signed(N_BITS - 1 DOWNTO 0);

  SIGNAL CONTINUExS : STD_LOGIC;

BEGIN

  -----------------------------------------------------------------------------
  -- 1) FSM state register
  -----------------------------------------------------------------------------
  p_state_reg : PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF RSTxRI = '1' THEN
      MandelSTATExDP <= INIT_PIXEL;
    ELSIF rising_edge(CLKxCI) THEN
      MandelSTATExDP <= MandelSTATExDN;
    END IF;
  END PROCESS p_state_reg;

  -----------------------------------------------------------------------------
  -- 2) Pixel and c counters registers
  -----------------------------------------------------------------------------
  p_counters_reg : PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF RSTxRI = '1' THEN
      -- Start at top-left pixel and top-left complex coordinate
      XPixxDP <= (OTHERS => '0');
      YPixxDP <= (OTHERS => '0');

      C_RE_xDP <= C_RE_0; -- -2 in Q format
      C_IM_xDP <= C_IM_0; -- -1 in Q format

    ELSIF rising_edge(CLKxCI) THEN
      XPixxDP <= XPixxDN;
      YPixxDP <= YPixxDN;

      C_RE_xDP <= C_RE_xDN;
      C_IM_xDP <= C_IM_xDN;
    END IF;
  END PROCESS p_counters_reg;

  -----------------------------------------------------------------------------
  -- 3) z and ITER registers
  -----------------------------------------------------------------------------
  p_iter_reg : PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF RSTxRI = '1' THEN
      Z_RE_xDP <= (OTHERS => '0');
      Z_IM_xDP <= (OTHERS => '0');
      ITERxDP <= (OTHERS => '0');

    ELSIF rising_edge(CLKxCI) THEN
      Z_RE_xDP <= Z_RE_xDN;
      Z_IM_xDP <= Z_IM_xDN;
      ITERxDP <= ITERxDN;
    END IF;
  END PROCESS p_iter_reg;

  -----------------------------------------------------------------------------
  -- 4) Next pixel / c logic (raster scan)
  --    Only advances when FSM is in OUTPUT_PIXEL
  -----------------------------------------------------------------------------
  p_counters_next : PROCESS (ALL)
  BEGIN
    -- Default: hold
    XPixxDN <= XPixxDP;
    YPixxDN <= YPixxDP;
    C_RE_xDN <= C_RE_xDP;
    C_IM_xDN <= C_IM_xDP;

    IF MandelSTATExDP = OUTPUT_PIXEL THEN
      -- End of line? (last X in visible region)
      IF XPixxDP = to_unsigned(HS_DISPLAY - 1, COORD_BW) THEN

        -- Last line too? (bottom-right visible pixel)
        IF YPixxDP = to_unsigned(VS_DISPLAY - 1, COORD_BW) THEN
          -- Stay at last pixel; TB will stop.
          XPixxDN <= XPixxDP;
          YPixxDN <= YPixxDP;
          C_RE_xDN <= C_RE_xDP;
          C_IM_xDN <= C_IM_xDP;
        ELSE
          -- Next line
          XPixxDN <= (OTHERS => '0');
          YPixxDN <= YPixxDP + 1;
          C_RE_xDN <= C_RE_0; -- restart real axis
          C_IM_xDN <= C_IM_xDP + C_IM_INC; -- one step in imaginary axis
        END IF;
      ELSE
        -- Next pixel in same line
        XPixxDN <= XPixxDP + 1;
        C_RE_xDN <= C_RE_xDP + C_RE_INC; -- one step in real axis
        C_IM_xDN <= C_IM_xDP; -- same imaginary value
      END IF;
    END IF;
  END PROCESS p_counters_next;

  -----------------------------------------------------------------------------
  -- 5) Mandelbrot math (combinational)
  --    z_next = z^2 + c, escape condition on |z|^2 and ITER
  -----------------------------------------------------------------------------
  -- Products
  Z_RE_sqxS <= Z_RE_xDP * Z_RE_xDP; -- Q(2*N_BITS)
  Z_IM_sqxS <= Z_IM_xDP * Z_IM_xDP;
  Z_RE_IM_prodxS <= Z_RE_xDP * Z_IM_xDP;

  -- |z|^2 = z_r^2 + z_i^2  (still scaled by 2^(2*N_FRAC))
  MagSq_sumxS <= Z_RE_sqxS + Z_IM_sqxS;

  -- Shift right by N_FRAC: now effectively scaled by 2^N_FRAC
  MagSq_QxS <= unsigned(shift_right(MagSq_sumxS, N_FRAC));

  -- Escape condition:
  --   |z|^2 < 4  <=>  |z|^2 * 2^N_FRAC < 4 * 2^N_FRAC = ITER_LIM
  --   and ITER < MAX_ITER
  CONTINUExS <= '1' WHEN
    (MagSq_QxS < to_unsigned(ITER_LIM, 2 * N_BITS)) AND
    (ITERxDP < to_unsigned(MAX_ITER, MEM_DATA_BW))
    ELSE
    '0';

  -- Next z = z^2 + c
  -- Real: (z_r^2 - z_i^2) >> N_FRAC  + c_r
  Z_RE_next_tmpxS <= resize(
    shift_right(Z_RE_sqxS - Z_IM_sqxS, N_FRAC),
    N_BITS
    );

  -- Imag: (2*z_r*z_i) >> N_FRAC + c_i  (2*z_r*z_i = (z_r*z_i) << 1)
  Z_IM_next_tmpxS <= resize(
    shift_right(shift_left(Z_RE_IM_prodxS, 1), N_FRAC),
    N_BITS
    );

  Z_RE_nextxS <= Z_RE_next_tmpxS + C_RE_xDP;
  Z_IM_nextxS <= Z_IM_next_tmpxS + C_IM_xDP;

  -----------------------------------------------------------------------------
  -- 6) Next z / ITER logic driven by FSM state
  -----------------------------------------------------------------------------
  p_iter_next : PROCESS (ALL)
  BEGIN
    -- Default: hold
    Z_RE_xDN <= Z_RE_xDP;
    Z_IM_xDN <= Z_IM_xDP;
    ITERxDN <= ITERxDP;

    CASE MandelSTATExDP IS

        -- Load initial conditions for current pixel: z := c, ITER := 0
      WHEN INIT_PIXEL =>
        Z_RE_xDN <= C_RE_xDP;
        Z_IM_xDN <= C_IM_xDP;
        ITERxDN <= (OTHERS => '0');

        -- One iteration per cycle while CONTINUExS = '1'
      WHEN ITERATE =>
        IF CONTINUExS = '1' THEN
          Z_RE_xDN <= Z_RE_nextxS;
          Z_IM_xDN <= Z_IM_nextxS;
          ITERxDN <= ITERxDP + 1;
        END IF;

        -- OUTPUT_PIXEL: just hold z, ITER while pixel/c counters advance
      WHEN OUTPUT_PIXEL =>
        -- Explicitly hold everything (defaults already do this)
        Z_RE_xDN <= Z_RE_xDP;
        Z_IM_xDN <= Z_IM_xDP;
        ITERxDN <= ITERxDP;

    END CASE;
  END PROCESS p_iter_next;

  -----------------------------------------------------------------------------
  -- 7) FSM next-state logic
  -----------------------------------------------------------------------------
  p_next_state : PROCESS (ALL)
  BEGIN
    MandelSTATExDN <= MandelSTATExDP;

    CASE MandelSTATExDP IS

      WHEN INIT_PIXEL =>
        MandelSTATExDN <= ITERATE;

      WHEN ITERATE =>
        IF CONTINUExS = '1' THEN
          MandelSTATExDN <= ITERATE;
        ELSE
          MandelSTATExDN <= OUTPUT_PIXEL;
        END IF;

      WHEN OUTPUT_PIXEL =>
        -- One-cycle output pulse, then new pixel
        MandelSTATExDN <= INIT_PIXEL;

      WHEN OTHERS =>
        MandelSTATExDN <= INIT_PIXEL;
    END CASE;
  END PROCESS p_next_state;

  -----------------------------------------------------------------------------
  -- 8) Outputs
  -----------------------------------------------------------------------------
  -- One-cycle write-enable when a pixel is ready
  WExSO <= '1' WHEN MandelSTATExDP = OUTPUT_PIXEL ELSE
    '0';

  -- Current pixel coordinates
  XxDO <= XPixxDP;
  YxDO <= YPixxDP;

  -- Iteration count used as "colour"
  ITERxDO <= ITERxDP;

END ARCHITECTURE rtl;
--=============================================================================
-- END ARCHITECTURE
--=============================================================================