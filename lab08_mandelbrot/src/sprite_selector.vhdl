--=============================================================================
-- @file sprite_selector.vhdl
--=============================================================================
-- Simple FSM to cycle through sprites on button press (edge-detected)
-- Debounce by sampling once per frame using VSEdgexSI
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