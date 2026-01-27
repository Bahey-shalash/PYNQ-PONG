--=============================================================================
-- File: sprite_selector.vhdl
--=============================================================================
-- Entity:      sprite_selector
-- Description: Button-controlled sprite selection FSM. Cycles through available
--              ball sprites on button press with built-in debouncing. Samples
--              button state once per frame (synchronized to VSEdge) to prevent
--              multiple triggers from a single press.
--
-- Ports:
--   Inputs:
--     CLKxCI          : 75 MHz system clock
--     RSTxRI          : Active-high synchronous reset
--     ButtonxSI       : Sprite switch button (active HIGH)
--     VSEdgexSI       : Frame sync pulse (debounce sampling trigger)
--   Outputs:
--     SpriteSelxDO[1:0] : Current sprite selection (0=potato, 1=broccoli, 2=burg)
--
-- Generics:
--   NUM_SPRITES : Number of available sprites (default 3)
--
-- Behavior:
--   - Button state sampled once per frame (at VSEdge)
--   - Rising edge detection on sampled button value
--   - Sprite index increments and wraps on detected press
--   - Debouncing achieved by 70 Hz sampling rate (~14ms per sample)
--
-- Architecture: RTL (registered state with combinational edge detection)
-- Clock Domain: CLK75 (state updates synchronized to VSEdge)
-- Dependencies: None (standalone module)
--
-- Authors:     Bahey Shalash, Hugo Svolgaard
-- Course:      Digital System Design (DSD) - EPFL
-- Version:     1.0
-- Date:        2025-12-13
--=============================================================================
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY sprite_selector IS
    GENERIC (
        NUM_SPRITES : NATURAL := 3
    );
    PORT (
        CLKxCI : IN STD_LOGIC;
        RSTxRI : IN STD_LOGIC;
        ButtonxSI : IN STD_LOGIC;
        VSEdgexSI : IN STD_LOGIC;
        SpriteSelxDO : OUT unsigned(2-1 DOWNTO 0) -- 0=potato, 1=broccoli, 2=burg
    );
END ENTITY sprite_selector;

ARCHITECTURE rtl OF sprite_selector IS
    SIGNAL SpriteSelxDP : unsigned(1 DOWNTO 0);
    SIGNAL ButtonPrevxDP : STD_LOGIC;

    SIGNAL SpriteSelxDN : unsigned(1 DOWNTO 0);
    SIGNAL ButtonPrevxDN : STD_LOGIC;

    SIGNAL ButtonEdgexS : STD_LOGIC;
BEGIN

    -----------------------------------------------------------------------------
    -- Combinational: edge detect + next-state logic
    -----------------------------------------------------------------------------
    ButtonEdgexS <= ButtonxSI AND (NOT ButtonPrevxDP); -- rising edge vs sampled prev

    p_comb : PROCESS (ALL)
    BEGIN
        -- defaults: hold state
        SpriteSelxDN <= SpriteSelxDP;
        ButtonPrevxDN <= ButtonPrevxDP;

        IF VSEdgexSI = '1' THEN
            -- sample button once per frame (debounce)
            ButtonPrevxDN <= ButtonxSI;

            -- cycle sprite on detected press
            IF ButtonEdgexS = '1' THEN
                IF SpriteSelxDP = to_unsigned(NUM_SPRITES - 1, SpriteSelxDP'length) THEN
                    SpriteSelxDN <= (OTHERS => '0');
                ELSE
                    SpriteSelxDN <= SpriteSelxDP + 1;
                END IF;
            END IF;
        END IF;
    END PROCESS;

    -----------------------------------------------------------------------------
    -- Sequential: registers
    -----------------------------------------------------------------------------
    p_reg : PROCESS (CLKxCI, RSTxRI)
    BEGIN
        IF RSTxRI = '1' THEN
            SpriteSelxDP <= (OTHERS => '0');
            ButtonPrevxDP <= '0';
        ELSIF rising_edge(CLKxCI) THEN
            SpriteSelxDP <= SpriteSelxDN;
            ButtonPrevxDP <= ButtonPrevxDN;
        END IF;
    END PROCESS;

    SpriteSelxDO <= SpriteSelxDP;

END ARCHITECTURE rtl;