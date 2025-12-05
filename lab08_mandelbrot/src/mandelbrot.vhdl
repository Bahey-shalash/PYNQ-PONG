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
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE rtl OF mandelbrot IS

  TYPE MandelbrotFSM IS (INIT_PIXEL, ITERATE, OUTPUT_PIXEL);
  -- Load initial conditions for a new pixel (z := c, ITER := 0)
  -- Perform one Mandelbrot iteration z := z^2 + c per cycle
  -- Pixel done: assert WExSO for one cycle, advance to next (X,Y,c)
  -----------------------------------------------------------------------------
  -- FSM state registers
  -----------------------------------------------------------------------------
  SIGNAL MandelSTATExDP, MandelSTATExDN : MandelbrotFSM;

  --TODO: fSM internal signals 
  --=============================================================================
  -- ARCHITECTURE BEGIN
  --=============================================================================
BEGIN

  -----------------------------------------------------------------------------
  -- 1) State register (DP <= DN on each clock)
  -----------------------------------------------------------------------------
  p_state_reg : PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF RSTxRI = '1' THEN
      -- On reset, start by initializing the very first pixel
      MandelSTATExDP <= INIT_PIXEL;

    ELSIF rising_edge(CLKxCI) THEN
      MandelSTATExDP <= MandelSTATExDN;
    END IF;
  END PROCESS p_state_reg;
  -----------------------------------------------------------------------------
  -- 2) Next-state logic (pure combinational FSM)
  -----------------------------------------------------------------------------
  p_next_state : PROCESS (ALL)
  BEGIN
    -- Default: hold state
    MandelSTATExDN <= MandelSTATExDP;

    CASE MandelSTATExDP IS

        -------------------------------------------------------------------------
        -- INIT_PIXEL:
        --   - here we will:
        --       * set z := c (z_0 = c)
        --       * reset ITER := 0
        --   - then move to ITERATE
        -------------------------------------------------------------------------
      WHEN INIT_PIXEL =>
        -- TODO: add datapath control for initializing z and ITER
        MandelSTATExDN <= ITERATE;

        -------------------------------------------------------------------------
        -- ITERATE:
        --   - here we will:
        --       * compute one iteration: z_next = z^2 + c
        --       * increment ITER
        --       * check:
        --           - |z|^2 < 4  (bounded?)
        --           - ITER < MAX_ITER
        --     If still inside set and under limit → stay in ITERATE
        --     Else → go to OUTPUT_PIXEL
        -------------------------------------------------------------------------
      WHEN ITERATE =>
        -- TODO: read CONTINUExS (|z|^2 < 4 AND ITER < MAX_ITER) once we add it
        -- IF CONTINUExS = '1' THEN
        --   MandelSTATExDN <= ITERATE;
        -- ELSE
        --   MandelSTATExDN <= OUTPUT_PIXEL;
        -- END IF;

        -- Temporary: always go directly to OUTPUT_PIXEL (will be replaced)
        MandelSTATExDN <= OUTPUT_PIXEL;

        -------------------------------------------------------------------------
        -- OUTPUT_PIXEL:
        --   - here we will:
        --       * assert WExSO for one cycle
        --       * keep XxDO, YxDO, ITERxDO stable for memory write
        --       * update pixel counters (X,Y) and c counters (C_RE, C_IM)
        --       * decide if we still have pixels:
        --           - if more pixels: go back to INIT_PIXEL
        --           - if last pixel done: can stay here (TB will stop)
        -------------------------------------------------------------------------
      WHEN OUTPUT_PIXEL =>
        -- TODO: add logic:
        --   * pulse WExSO
        --   * increment XPix / YPix and C_RE / C_IM
        MandelSTATExDN <= INIT_PIXEL;

      WHEN OTHERS =>
        MandelSTATExDN <= INIT_PIXEL;

    END CASE;
  END PROCESS p_next_state;

  -----------------------------------------------------------------------------
  -- 3) Temporary outputs (so the file compiles for now)
  --    We will replace these with proper registered outputs later.
  -----------------------------------------------------------------------------
  WExSO <= '0';
  XxDO <= (OTHERS => '0');
  YxDO <= (OTHERS => '0');
  ITERxDO <= (OTHERS => '0');

END ARCHITECTURE rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================