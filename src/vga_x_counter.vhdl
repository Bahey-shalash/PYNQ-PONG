--=============================================================================
-- File: vga_x_counter.vhdl
--=============================================================================
-- Entity:      vga_x_counter
-- Description: Horizontal pixel counter for VGA timing. Counts from 0 to
--              HS_TOTAL-1 (1327) at 75 MHz, wrapping each horizontal line.
--              Provides the X coordinate for pixel addressing and timing.
--
-- Ports:
--   Inputs:
--     CLKxCI          : 75 MHz pixel clock
--     RSTxRI          : Active-high synchronous reset
--   Outputs:
--     OUT_XxSO[11:0]  : Current horizontal pixel count (0 to 1327)
--
-- Timing: Increments every clock cycle, wraps after HS_TOTAL (1328) cycles
-- Architecture: RTL (registered counter with combinational next-state)
-- Clock Domain: CLK75 (75 MHz)
-- Dependencies: dsd_prj_pkg (HS_TOTAL_U constant)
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
ENTITY vga_x_counter IS
    PORT (
        CLKxCI : IN STD_LOGIC;
        RSTxRI : IN STD_LOGIC;
        OUT_XxSO : OUT unsigned(COORD_BW - 1 DOWNTO 0)
    );
END vga_x_counter;

ARCHITECTURE rtl OF vga_x_counter IS

    SIGNAL CNTxDN, CNTxDP : unsigned(COORD_BW - 1 DOWNTO 0);

BEGIN
    -- Register (flip-flop) for the horizontal counter
    PROCESS (CLKxCI, RSTxRI)
    BEGIN
        IF (RSTxRI = '1') THEN
            CNTxDP <= (OTHERS => '0');
        ELSIF rising_edge(CLKxCI) THEN
            CNTxDP <= CNTxDN;
        END IF;
    END PROCESS;

    -- Next-state logic: count 0 .. HS_TOTAL-1 then wrap
    PROCESS (ALL)
    BEGIN
        CNTxDN <= CNTxDP; -- default
        IF CNTxDP = HS_TOTAL_U - 1 THEN
            CNTxDN <= (OTHERS => '0');
        ELSE
            CNTxDN <= CNTxDP + 1;
        END IF;
    END PROCESS;

    -- Output current X coordinate (raw horizontal counter)
    OUT_XxSO <= CNTxDP;

END ARCHITECTURE rtl;