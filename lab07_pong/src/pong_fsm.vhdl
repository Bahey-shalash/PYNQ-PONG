--=============================================================================
-- @file pong_fsm.vhdl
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
-- pong_fsm
--
-- @brief This file specifies a basic circuit for the pong game. Note that coordinates are counted
-- from the upper left corner of the screen.
--
--=============================================================================

--=============================================================================
-- ENTITY DECLARATION FOR PONG_FSM
--=============================================================================
ENTITY pong_fsm IS
  PORT (
    CLKxCI : IN STD_LOGIC;
    RSTxRI : IN STD_LOGIC;

    -- Controls from push buttons
    LeftxSI : IN STD_LOGIC;
    RightxSI : IN STD_LOGIC;

    -- Coordinate from VGA
    VgaXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
    VgaYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

    -- Signals from video interface to synchronize (HIGH for 1 CC, when vertical sync starts)
    VSEdgexSI : IN STD_LOGIC;

    -- Ball and plate coordinates
    BallXxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);
    BallYxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);
    PlateXxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0)
  );
END pong_fsm;

--=============================================================================
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE rtl OF pong_fsm IS

  TYPE PongFSM IS (STOPPED, STARTED);
  -- TODO: Implement your code here
  -- Plate ======================================================================
  SIGNAL PLATECNTxDN, PLATECNTxDP : unsigned(COORD_BW - 1 DOWNTO 0);
  -- Pong Game States ===========================================================
  SIGNAL PONGSTATExDN, PONGSTATExDP : PongFSM;
  --=============================================================================
  -- ARCHITECTURE BEGIN
  --=============================================================================
BEGIN

  -----------------------------------------------------------------------------
  -- State & plate registers
  -----------------------------------------------------------------------------
  PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF (RSTxRI = '1') THEN
      PLATECNTxDP <= (OTHERS => '0');
      PONGSTATExDP <= STOPPED;
    ELSIF rising_edge(CLKxCI) THEN
      IF VSEdgexSI = '1' THEN
        PLATECNTxDP <= PLATECNTxDN;
        PONGSTATExDP <= PONGSTATExDN;
      END IF;
    END IF;
  END PROCESS;

  -----------------------------------------------------------------------------
  -- Next-state & next-plate logic (combinational)
  -----------------------------------------------------------------------------
  PROCESS (ALL)
  BEGIN
    -- defaults: hold state and position
    PONGSTATExDN <= PONGSTATExDP;
    PLATECNTxDN <= PLATECNTxDP;

    CASE PONGSTATExDP IS

      WHEN STOPPED =>
        -- Start the game when both buttons are pressed
        IF (LeftxSI = '1' AND RightxSI = '1') THEN
          PONGSTATExDN <= STARTED;
        END IF;

      WHEN STARTED =>
        -- Move plate right
        IF (RightxSI = '1' AND LeftxSI = '0' AND
          PLATECNTxDP < to_unsigned(HS_DISPLAY - PLATE_WIDTH, COORD_BW)) THEN
          PLATECNTxDN <= PLATECNTxDP + to_unsigned(PLATE_STEP_X, COORD_BW);

          -- Move plate left
        ELSIF (LeftxSI = '1' AND RightxSI = '0' AND
          PLATECNTxDP > to_unsigned(0, COORD_BW)) THEN
          PLATECNTxDN <= PLATECNTxDP - to_unsigned(PLATE_STEP_X, COORD_BW);
        END IF;
        --hgv

    END CASE;
  END PROCESS;

  -----------------------------------------------------------------------------
  -- Outputs
  -----------------------------------------------------------------------------
  PlateXxDO <= PLATECNTxDP;

  -- TODO: placeholder keep ball fixed at (0,0)
  BallXxDO <= (OTHERS => '0');
  BallYxDO <= (OTHERS => '0');

END rtl;
--=============================================================================
-- END ARCHITECTURE
--=============================================================================