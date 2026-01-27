--=============================================================================
-- File: vga_y_counter.vhdl
--=============================================================================
-- Entity:      vga_y_counter
-- Description: Vertical line counter for VGA timing. Increments once per
--              completed horizontal line (when X counter reaches HS_TOTAL-1).
--              Counts from 0 to VS_TOTAL-1 (805) and wraps each frame.
--
-- Ports:
--   Inputs:
--     CLKxCI          : 75 MHz pixel clock
--     RSTxRI          : Active-high synchronous reset
--     pixelXxSI[11:0] : Horizontal counter value (for end-of-line detection)
--   Outputs:
--     OUT_YxSO[11:0]  : Current vertical line count (0 to 805)
--
-- Timing: Increments at end of each line, wraps after VS_TOTAL (806) lines
-- Architecture: RTL (registered counter with combinational next-state)
-- Clock Domain: CLK75 (75 MHz)
-- Dependencies: dsd_prj_pkg (HS_TOTAL_U, VS_TOTAL_U constants)
--
-- Authors:     Bahey Shalash, Hugo Svolgaard
-- Course:      Digital System Design (DSD) - EPFL
-- Version:     1.0
-- Date:        2025-12-13
--=============================================================================
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;

ENTITY vga_y_counter IS
    PORT (
        CLKxCI : IN STD_LOGIC;
        RSTxRI : IN STD_LOGIC;
        pixelXxSI : IN unsigned(COORD_BW - 1 DOWNTO 0); -- horizontal counter
        OUT_YxSO : OUT unsigned(COORD_BW - 1 DOWNTO 0) -- vertical counter
    );
END ENTITY vga_y_counter;

ARCHITECTURE rtl OF vga_y_counter IS

    SIGNAL CNTxDN, CNTxDP : unsigned(COORD_BW - 1 DOWNTO 0);

BEGIN

    -- Register (flip-flop) for vertical counter
    PROCESS (CLKxCI, RSTxRI)
    BEGIN
        IF (RSTxRI = '1') THEN
            CNTxDP <= (OTHERS => '0');
        ELSIF rising_edge(CLKxCI) THEN
            CNTxDP <= CNTxDN;
        END IF;
    END PROCESS;

    -- Next-state logic:
    -- Increment once per completed horizontal line (pixelXxSI at HS_TOTAL-1),
    -- and wrap after VS_TOTAL lines.
    PROCESS (ALL)
    BEGIN
        CNTxDN <= CNTxDP; -- default: hold value
        IF pixelXxSI = HS_TOTAL_U - 1 THEN -- end of line
            IF CNTxDP = VS_TOTAL_U - 1 THEN
                CNTxDN <= (OTHERS => '0'); -- wrap frame
            ELSE
                CNTxDN <= CNTxDP + 1; -- next line
            END IF;
        END IF;
    END PROCESS;

    OUT_YxSO <= CNTxDP;

END ARCHITECTURE rtl;