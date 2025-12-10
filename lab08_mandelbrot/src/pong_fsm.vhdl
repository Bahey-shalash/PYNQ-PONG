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
    PlateXxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);

    -- Score output
    ScorexDO : OUT unsigned(11 DOWNTO 0);
    GameOverxSO : OUT STD_LOGIC
  );
END pong_fsm;

--=============================================================================
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE rtl OF pong_fsm IS

  TYPE PongFSM IS (STOPPED, STARTED, GAME_OVER);

  -- Plate registers
  SIGNAL PlateXPosxDN, PlateXPosxDP : unsigned(COORD_BW - 1 DOWNTO 0);

  -- Game state
  SIGNAL PONGSTATExDN, PONGSTATExDP : PongFSM;

  -- Ball position
  SIGNAL BALLXxDN, BALLXxDP : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL BALLYxDN, BALLYxDP : unsigned(COORD_BW - 1 DOWNTO 0);

  -- Ball direction (0 = left/up, 1 = right/down)
  SIGNAL BallDirX_DN, BallDirX_DP : STD_LOGIC;
  SIGNAL BallDirY_DN, BallDirY_DP : STD_LOGIC;

  -- Button sampling
  SIGNAL LeftxBtn, RightxBtn : STD_LOGIC;

  -- Score tracking
  SIGNAL ScorexDN, ScorexDP : unsigned(11 DOWNTO 0);
  SIGNAL HitDetectedxS : STD_LOGIC;

BEGIN
  ---------------------------------------------------------------------------
  -- Sequential logic (registers update on VSEdge)
  ---------------------------------------------------------------------------
  PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF RSTxRI = '1' THEN
      -- Plate initial position (middle of the bottom)
      PlateXPosxDP <= to_unsigned(HS_DISPLAY/2 - PLATE_WIDTH/2, COORD_BW);
      PONGSTATExDP <= STOPPED;

      -- Ball initial state (middle of the display)
      BALLXxDP <= to_unsigned(HS_DISPLAY/2, COORD_BW);
      BALLYxDP <= to_unsigned(VS_DISPLAY/2, COORD_BW);

      BallDirX_DP <= '1'; -- right
      BallDirY_DP <= '0'; -- up

      LeftxBtn <= '0';
      RightxBtn <= '0';

      ScorexDP <= (OTHERS => '0');

    ELSIF rising_edge(CLKxCI) THEN
      IF VSEdgexSI = '1' THEN
        -- sample buttons once per frame
        LeftxBtn <= LeftxSI;
        RightxBtn <= RightxSI;

        -- update registers
        PlateXPosxDP <= PlateXPosxDN;
        PONGSTATExDP <= PONGSTATExDN;

        BALLXxDP <= BALLXxDN;
        BALLYxDP <= BALLYxDN;
        BallDirX_DP <= BallDirX_DN;
        BallDirY_DP <= BallDirY_DN;

        ScorexDP <= ScorexDN;
      END IF;
    END IF;
  END PROCESS;

  ---------------------------------------------------------------------------
  -- Hit detection for scoring
  ---------------------------------------------------------------------------
  HitDetectedxS <= '1' WHEN
    (BALLYxDP >= to_unsigned(PLATE_COLLISION_Y - BALL_HEIGHT, COORD_BW) AND
    BALLXxDP + to_unsigned(BALL_WIDTH, COORD_BW) >= PlateXPosxDP AND
    BALLXxDP <= PlateXPosxDP + to_unsigned(PLATE_WIDTH, COORD_BW) AND
    BallDirY_DP = '1') -- Only count when ball is moving down
    ELSE
    '0';

  ---------------------------------------------------------------------------
  -- Combinational next-state logic
  ---------------------------------------------------------------------------
  PROCESS (ALL)
  BEGIN
    -- defaults: hold everything
    PlateXPosxDN <= PlateXPosxDP;
    PONGSTATExDN <= PONGSTATExDP;

    BALLXxDN <= BALLXxDP;
    BALLYxDN <= BALLYxDP;
    BallDirX_DN <= BallDirX_DP;
    BallDirY_DN <= BallDirY_DP;

    ScorexDN <= ScorexDP;

    CASE PONGSTATExDP IS

        -----------------------------------------------------------------------
        -- STOPPED : waiting for both buttons
        -----------------------------------------------------------------------
      WHEN STOPPED =>
        -- Ball reset to center
        BALLXxDN <= to_unsigned(HS_DISPLAY/2, COORD_BW);
        BALLYxDN <= to_unsigned(VS_DISPLAY/2, COORD_BW);
        BallDirX_DN <= '1'; -- right
        BallDirY_DN <= '0'; -- up

        ScorexDN <= (OTHERS => '0'); -- Reset score

        IF LeftxBtn = '1' AND RightxBtn = '1' THEN
          PONGSTATExDN <= STARTED;
        ELSE
          PONGSTATExDN <= STOPPED;
        END IF;

        -----------------------------------------------------------------------
        -- STARTED  game running
        -----------------------------------------------------------------------
      WHEN STARTED =>

        ---------------------------------------------------------------------
        -- Plate movement
        ---------------------------------------------------------------------
        IF RightxBtn = '1' AND LeftxBtn = '0' THEN
          IF PlateXPosxDP + to_unsigned(PLATE_STEP_X, COORD_BW)
            <= to_unsigned(HS_DISPLAY - PLATE_WIDTH, COORD_BW) THEN
            PlateXPosxDN <= PlateXPosxDP + to_unsigned(PLATE_STEP_X, COORD_BW);
          ELSE
            PlateXPosxDN <= to_unsigned(HS_DISPLAY - PLATE_WIDTH, COORD_BW);
          END IF;

        ELSIF LeftxBtn = '1' AND RightxBtn = '0' THEN
          IF PlateXPosxDP >= to_unsigned(PLATE_STEP_X, COORD_BW) THEN
            PlateXPosxDN <= PlateXPosxDP - to_unsigned(PLATE_STEP_X, COORD_BW);
          ELSE
            PlateXPosxDN <= to_unsigned(0, COORD_BW);
          END IF;

        ELSE
          PlateXPosxDN <= PlateXPosxDP; -- hold
        END IF;

        ---------------------------------------------------------------------
        -- 1) Decide direction changes based on *current* position (DP)
        ---------------------------------------------------------------------

        -- Left wall
        IF BALLXxDP <= to_unsigned(0, COORD_BW) THEN
          BallDirX_DN <= '1'; -- go right

          -- Right wall
        ELSIF BALLXxDP >= to_unsigned(HS_DISPLAY - BALL_WIDTH, COORD_BW) THEN
          BallDirX_DN <= '0'; -- go left

          -- Top wall
        ELSIF BALLYxDP <= to_unsigned(0, COORD_BW) THEN
          BallDirY_DN <= '1'; -- go down
          ---------------------------------------------------------------------
          --  Plate Collision Zone (BOUNCE ONLY)
          ---------------------------------------------------------------------
        ELSIF BALLYxDP >= to_unsigned(PLATE_COLLISION_Y - BALL_HEIGHT, COORD_BW) AND
          BALLYxDP < to_unsigned(VS_DISPLAY - BALL_HEIGHT, COORD_BW) THEN

          -- Check X overlap with plate
          IF (BALLXxDP + to_unsigned(BALL_WIDTH, COORD_BW) >= PlateXPosxDP) AND
            (BALLXxDP <= PlateXPosxDP + to_unsigned(PLATE_WIDTH, COORD_BW)) THEN

            --  Hit paddle → bounce up
            BallDirY_DN <= '0';

            IF HitDetectedxS = '1' AND ScorexDP < to_unsigned(SCORE_MAX, 12) THEN
              ScorexDN <= ScorexDP + 1;
            END IF;

          END IF;
          ---------------------------------------------------------------------
          --  True Bottom of Screen = GAME OVER
          ---------------------------------------------------------------------
        ELSIF BALLYxDP >= to_unsigned(VS_DISPLAY - BALL_HEIGHT, COORD_BW) THEN
          PONGSTATExDN <= GAME_OVER;

        END IF;

        ---------------------------------------------------------------------
        -- 2) Move ball once per frame using updated directions
        ---------------------------------------------------------------------
        -- X move
        IF BallDirX_DN = '1' THEN
          BALLXxDN <= BALLXxDP + to_unsigned(BALL_STEP_X, COORD_BW);
        ELSE
          BALLXxDN <= BALLXxDP - to_unsigned(BALL_STEP_X, COORD_BW);
        END IF;

        -- Y move
        IF BallDirY_DN = '1' THEN
          BALLYxDN <= BALLYxDP + to_unsigned(BALL_STEP_Y, COORD_BW);
        ELSE
          BALLYxDN <= BALLYxDP - to_unsigned(BALL_STEP_Y, COORD_BW);
        END IF;
        -----------------------------------------------------------------------
        -- GAME_OVER: display score and wait for restart
        -----------------------------------------------------------------------
      WHEN GAME_OVER =>
        -- Hold ball position
        BALLXxDN <= BALLXxDP;
        BALLYxDN <= BALLYxDP;

        -- Wait for both buttons to restart
        IF LeftxBtn = '1' AND RightxBtn = '1' THEN
          PONGSTATExDN <= STOPPED;
        END IF;
      WHEN OTHERS =>
        PONGSTATExDN <= STOPPED;

    END CASE;
  END PROCESS;

  ---------------------------------------------------------------------------
  -- Outputs to top level
  ---------------------------------------------------------------------------
  PlateXxDO <= PlateXPosxDP;
  BallXxDO <= BALLXxDP;
  BallYxDO <= BALLYxDP;
  ScorexDO <= ScorexDP;
  GameOverxSO <= '1' WHEN PONGSTATExDP = GAME_OVER ELSE
    '0';

END rtl;
--=============================================================================
-- END ARCHITECTURE
--=============================================================================