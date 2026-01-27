--=============================================================================
-- File: mandelbrot_top.vhdl
--=============================================================================
-- Entity:      mandelbrot_top
-- Description: Top-level entity for the PYNQ-PONG game system. Instantiates
--              and interconnects all major components: VGA controller, game
--              FSM, Mandelbrot fractal generator, sprite rendering pipeline,
--              and text display overlay. Manages clock generation (125MHz to
--              75MHz) and dual-port BRAM for background framebuffer.
--
-- Ports:
--   Inputs:
--     CLK125xCI       : 125 MHz system clock from PYNQ-Z2
--     RSTxRI          : Active-high synchronous reset (active HIGH)
--     LeftxSI         : Left paddle button (active HIGH)
--     RightxSI        : Right paddle button (active HIGH)
--     SwitchSpritexSI : Sprite selection button (cycles through sprites)
--   Outputs:
--     HSxSO           : VGA horizontal sync (active LOW)
--     VSxSO           : VGA vertical sync (active LOW)
--     RedxSO[3:0]     : VGA red channel (4-bit DAC)
--     GreenxSO[3:0]   : VGA green channel (4-bit DAC)
--     BluexSO[3:0]    : VGA blue channel (4-bit DAC)
--
-- Architecture: RTL with component instantiation
-- Clock Domain: CLK75 (75 MHz, derived from 125 MHz via clk_wiz_0)
--
-- Sprite Pipeline (per-pixel compositing order):
--   1. Background (Mandelbrot from BRAM) -> 2. Ball sprite (selectable) ->
--   3. Plate sprite (caquelon) -> 4. Text overlay (score/game over) -> VGA
--
-- IP Dependencies:
--   - clk_wiz_0     : Xilinx Clock Wizard (125 MHz -> 75 MHz)
--   - blk_mem_gen_0 : Xilinx Block Memory Generator (64K x 12-bit dual-port)
--
-- Target:      PYNQ-Z2 (Xilinx Zynq-7000)
-- Authors:     Bahey Shalash, Hugo Svolgaard
-- Course:      Digital System Design (DSD) - EPFL
-- Version:     1.0
-- Date:        2025-12-13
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
-- ENTITY DECLARATION FOR MANDELBROT_TOP
--=============================================================================
ENTITY mandelbrot_top IS
  PORT (
    CLK125xCI : IN STD_LOGIC;
    RSTxRI : IN STD_LOGIC;

    -- Button inputs
    LeftxSI : IN STD_LOGIC;
    RightxSI : IN STD_LOGIC;
    SwitchSpritexSI : IN STD_LOGIC; -- NEW: Button to cycle sprites

    -- Timing outputs
    HSxSO : OUT STD_LOGIC;
    VSxSO : OUT STD_LOGIC;

    -- Data/color output
    RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END mandelbrot_top;

--=============================================================================
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE rtl OF mandelbrot_top IS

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

  -- Background colors from memory (Mandelbrot)
  SIGNAL BGRedxS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL BGGreenxS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL BGBluexS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

  -- Color to VGA controller (final stage)
  SIGNAL FinalRedxS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL FinalGreenxS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL FinalBluexS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

  -- Intermediate sprite pipeline colours
  SIGNAL BallRedxS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0); -- after ball sprite
  SIGNAL BallGreenxS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL BallBluexS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

  SIGNAL PlateRedxS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0); -- after caquelon sprite
  SIGNAL PlateGreenxS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL PlateBluexS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

  -- VGA coordinates
  SIGNAL XCoordxD : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL YCoordxD : unsigned(COORD_BW - 1 DOWNTO 0);

  SIGNAL VSEdgexS : STD_LOGIC; -- 1clk pulse at start of frame

  -- pong_fsm
  SIGNAL BallXxD : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL BallYxD : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL PlateXxD : unsigned(COORD_BW - 1 DOWNTO 0);

  -- mandelbrot
  SIGNAL MandelbrotWExS : STD_LOGIC; -- If 1, Mandelbrot writes
  SIGNAL MandelbrotXxD : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL MandelbrotYxD : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL MandelbrotITERxD : unsigned(MEM_DATA_BW - 1 DOWNTO 0); -- Iteration number from Mandelbrot

  -- Score and game state
  SIGNAL ScorexD : unsigned(11 DOWNTO 0);
  SIGNAL GameOverxS : STD_LOGIC;

  -- NEW: Sprite selection signal
  SIGNAL SpriteSelxD : unsigned(1 DOWNTO 0);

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

  COMPONENT blk_mem_gen_0 IS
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
  END COMPONENT blk_mem_gen_0;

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

      -- Frame-tick
      VSEdgexSO : OUT STD_LOGIC;

      -- Data/color output
      RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
    );
  END COMPONENT vga_controller;

  COMPONENT pong_fsm IS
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

      -- Score + game over
      ScorexDO : OUT unsigned(11 DOWNTO 0);
      GameOverxSO : OUT STD_LOGIC
    );
  END COMPONENT pong_fsm;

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

  -- NEW: Multi-sprite component (replaces ball_sprite)
  COMPONENT ball_multi_sprite IS
    PORT (
      XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
      YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
      BallXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
      BallYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
      SpriteSelxDI : IN unsigned(1 DOWNTO 0);
      BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
    );
  END COMPONENT ball_multi_sprite;

  -- NEW: Sprite selector component
  COMPONENT sprite_selector IS
    GENERIC (
      NUM_SPRITES : NATURAL := 3
    );
    PORT (
      CLKxCI : IN STD_LOGIC;
      RSTxRI : IN STD_LOGIC;
      ButtonxSI : IN STD_LOGIC;
      VSEdgexSI : IN STD_LOGIC;
      SpriteSelxDO : OUT unsigned(1 DOWNTO 0)
    );
  END COMPONENT sprite_selector;

  COMPONENT plate_sprite IS
    PORT (
      XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
      YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

      PlateXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

      BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

      RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
    );
  END COMPONENT plate_sprite;

  COMPONENT text_display IS
    PORT (
      XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
      YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

      ScorexDI : IN unsigned(11 DOWNTO 0);
      GameOverxSI : IN STD_LOGIC;

      BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

      RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
      BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
    );
  END COMPONENT text_display;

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

    -- final colours into VGA
    RedxSI => FinalRedxS,
    GreenxSI => FinalGreenxS,
    BluexSI => FinalBluexS,

    HSxSO => HSxSO,
    VSxSO => VSxSO,

    VSEdgexSO => VSEdgexS,

    XCoordxDO => XCoordxD,
    YCoordxDO => YCoordxD,

    RedxSO => RedxSO,
    GreenxSO => GreenxSO,
    BluexSO => BluexSO
  );

  i_pong_fsm : pong_fsm
  PORT MAP(
    CLKxCI => CLK75xC,
    RSTxRI => RSTxRI,

    RightxSI => RightxSI,
    LeftxSI => LeftxSI,

    VgaXxDI => XCoordxD,
    VgaYxDI => YCoordxD,

    VSEdgexSI => VSEdgexS,

    BallXxDO => BallXxD,
    BallYxDO => BallYxD,
    PlateXxDO => PlateXxD,

    ScorexDO => ScorexD,
    GameOverxSO => GameOverxS
  );

  i_mandelbrot : mandelbrot
  PORT MAP(
    CLKxCI => CLK75xC,
    RSTxRI => RSTxRI,

    WExSO => MandelbrotWExS,
    XxDO => MandelbrotXxD,
    YxDO => MandelbrotYxD,
    ITERxDO => MandelbrotITERxD
  );

  -- NEW: Sprite selector instance
  i_sprite_selector : sprite_selector
  GENERIC MAP(
    NUM_SPRITES => 3
  )
  PORT MAP(
    CLKxCI => CLK75xC,
    RSTxRI => RSTxRI,
    ButtonxSI => SwitchSpritexSI,
    VSEdgexSI => VSEdgexS,
    SpriteSelxDO => SpriteSelxD
  );

  --=============================================================================
  -- MEMORY SIGNAL MAPPING
  --=============================================================================

  -- Port A (write from Mandelbrot)
  ENAxS <= MandelbrotWExS;
  WEAxS <= (OTHERS => MandelbrotWExS);

  -- Address mapping: same tile scheme as VGA read:
  --   tileX = X / 4  → use bits [COORD_BW-1 .. 2]
  --   tileY = Y / 4
  --   addr = tileX + tileY * 256
  WrAddrAxD <= STD_LOGIC_VECTOR(
    resize(MandelbrotXxD(COORD_BW - 1 DOWNTO 2), MEM_ADDR_BW) +
    shift_left(
    resize(MandelbrotYxD(COORD_BW - 1 DOWNTO 2), MEM_ADDR_BW),
    8 -- 2^8 = 256 = HS_DISPLAY / 4
    )
    );

  -- Store iteration count as 12-bit "colour" (R,G,B = slices of ITER)
  DINAxD <= STD_LOGIC_VECTOR(MandelbrotITERxD);

  -- Port B (read for VGA)
  ENBxS <= '1';
  RdAddrBxD <= STD_LOGIC_VECTOR(
    resize(XCoordxD(COORD_BW - 1 DOWNTO 2), MEM_ADDR_BW) +
    shift_left(resize(YCoordxD(COORD_BW - 1 DOWNTO 2), MEM_ADDR_BW), 8)
    );

  -- Decode memory output into background RGB
  BGRedxS <= DOUTBxD(3 * COLOR_BW - 1 DOWNTO 2 * COLOR_BW);
  BGGreenxS <= DOUTBxD(2 * COLOR_BW - 1 DOWNTO 1 * COLOR_BW);
  BGBluexS <= DOUTBxD(1 * COLOR_BW - 1 DOWNTO 0 * COLOR_BW);

  --=============================================================================
  -- SPRITE PIPELINE: background -> ball -> caquelon -> text -> VGA
  --=============================================================================

  -- CHANGED: Multi-sprite (potato/broccoli/burg) on top of Mandelbrot background
  i_ball_multi_sprite : ball_multi_sprite
  PORT MAP(
    XCoordxDI => XCoordxD,
    YCoordxDI => YCoordxD,
    BallXxDI => BallXxD,
    BallYxDI => BallYxD,
    SpriteSelxDI => SpriteSelxD,
    BGRedxSI => BGRedxS,
    BGGreenxSI => BGGreenxS,
    BGBluexSI => BGBluexS,
    RedxSO => BallRedxS,
    GreenxSO => BallGreenxS,
    BluexSO => BallBluexS
  );

  -- Caquelon (fondue pot) on top of ball
  i_plate_sprite : plate_sprite
  PORT MAP(
    XCoordxDI => XCoordxD,
    YCoordxDI => YCoordxD,

    PlateXxDI => PlateXxD,

    BGRedxSI => BallRedxS,
    BGGreenxSI => BallGreenxS,
    BGBluexSI => BallBluexS,

    RedxSO => PlateRedxS,
    GreenxSO => PlateGreenxS,
    BluexSO => PlateBluexS
  );

  -- Text overlay (score + game over) on top of everything
  i_text_display : text_display
  PORT MAP(
    XCoordxDI => XCoordxD,
    YCoordxDI => YCoordxD,

    ScorexDI => ScorexD,
    GameOverxSI => GameOverxS,

    BGRedxSI => PlateRedxS,
    BGGreenxSI => PlateGreenxS,
    BGBluexSI => PlateBluexS,

    RedxSO => FinalRedxS,
    GreenxSO => FinalGreenxS,
    BluexSO => FinalBluexS
  );

END rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================