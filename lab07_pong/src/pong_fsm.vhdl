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
USE work.pong_pkg.ALL;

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

  -- TODO: Implement your code here
  PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF (RSTxRI = '1') THEN
      PLATECNTxDP <= (OTHERS => '0');
    ELSIF rising_edge(CLKxCI) THEN
      PLATECNTxDP <= PLATECNTxDN;
      PONGSTATExDP <= PONSTATExDN;
    END IF;
  END PROCESS;

  -- Game State Logic ==========================================================
  CASE PONGSTATExDP IS
    WHEN STOPPED =>
      IF (LeftxSI = '1' AND RightxSI = '1') THEN
        PONGSTATExDN <= STARTED;
      ELSE
        PONGSTATExDN <= STOPPED;
      END IF;
    WHEN STARTED =>
      -- Plate Counter Logic =======================================================
      -- If left pressed AND Coord > 0 | if right pressed and Coord < HS_DISPLAY
      PLATECNTxDN <= PLATECNTxDP + 1 WHEN (RightxSI = '1' AND LeftxSI = '0' AND PLATECNTxDP < 1024) ELSE
        PLATECNTxDP - 1 WHEN (LeftxSI = '1' AND RightxSI = '0' AND PLATECNTxDP > 0) ELSE
        PLATECNTxDP;

      PlateXxDO <= PLATECNTxDP;
      --===========================================================================

  END rtl;
  --=============================================================================
  -- ARCHITECTURE END
  --=============================================================================