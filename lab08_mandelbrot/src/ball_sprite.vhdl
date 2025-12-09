--=============================================================================
-- @file ball_sprite.vhdl
--=============================================================================
-- Draws the "ball" as a broccoli sprite on top of a background.
--=============================================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;

ENTITY ball_sprite IS
    PORT (
        XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
        YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

        BallXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
        BallYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

        BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

        RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
    );
END ENTITY ball_sprite;

ARCHITECTURE rtl OF ball_sprite IS

    ---------------------------------------------------------------------------
    -- Broccoli sprite layout (offsets inside the 28×28 sprite)
    ---------------------------------------------------------------------------

    -- Full canopy default area (roughly the whole 28×18 top)
    CONSTANT BROC_CANOPY_Y1 : NATURAL := 18;

    -- Dark inner region (big central blob)
    CONSTANT BROC_DARK_X0 : NATURAL := 4;
    CONSTANT BROC_DARK_X1 : NATURAL := 24;
    CONSTANT BROC_DARK_Y0 : NATURAL := 4;
    CONSTANT BROC_DARK_Y1 : NATURAL := 20;

    -- Light highlight region (top-right-ish)
    CONSTANT BROC_LIGHT_X0 : NATURAL := 8;
    CONSTANT BROC_LIGHT_X1 : NATURAL := 20;
    CONSTANT BROC_LIGHT_Y0 : NATURAL := 8;
    CONSTANT BROC_LIGHT_Y1 : NATURAL := 16;

    -- Stem region (bottom center)
    CONSTANT BROC_STEM_X0 : NATURAL := 12;
    CONSTANT BROC_STEM_X1 : NATURAL := 16;
    CONSTANT BROC_STEM_Y0 : NATURAL := 18;
    CONSTANT BROC_STEM_Y1 : NATURAL := 28;

BEGIN

    ---------------------------------------------------------------------------
    -- Combinational broccoli drawing
    ---------------------------------------------------------------------------
    p_broccoli : PROCESS (
        XCoordxDI, YCoordxDI,
        BallXxDI, BallYxDI,
        BGRedxSI, BGGreenxSI, BGBluexSI
        )
    BEGIN
        -- Default: transparent → keep background
        RedxSO <= BGRedxSI;
        GreenxSO <= BGGreenxSI;
        BluexSO <= BGBluexSI;

        -------------------------------------------------------------------------
        -- Check bounding box of broccoli sprite (28x28)
        -------------------------------------------------------------------------
        IF (XCoordxDI >= BallXxDI AND
            XCoordxDI < BallXxDI + to_unsigned(BALL_WIDTH, COORD_BW) AND
            YCoordxDI >= BallYxDI AND
            YCoordxDI < BallYxDI + to_unsigned(BALL_HEIGHT, COORD_BW)) THEN

            ---------------------------------------------------------------------
            -- Default canopy (medium green)
            ---------------------------------------------------------------------
            IF (YCoordxDI < BallYxDI + to_unsigned(BROC_CANOPY_Y1, COORD_BW)) THEN
                RedxSO <= BROC_R2;
                GreenxSO <= BROC_G2;
                BluexSO <= BROC_B2;
            END IF;

            ---------------------------------------------------------------------
            -- Dark inner patch
            ---------------------------------------------------------------------
            IF (XCoordxDI >= BallXxDI + to_unsigned(BROC_DARK_X0, COORD_BW) AND
                XCoordxDI < BallXxDI + to_unsigned(BROC_DARK_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(BROC_DARK_Y0, COORD_BW) AND
                YCoordxDI < BallYxDI + to_unsigned(BROC_DARK_Y1, COORD_BW)) THEN

                RedxSO <= BROC_R1;
                GreenxSO <= BROC_G1;
                BluexSO <= BROC_B1;
            END IF;

            ---------------------------------------------------------------------
            -- Light highlight patch
            ---------------------------------------------------------------------
            IF (XCoordxDI >= BallXxDI + to_unsigned(BROC_LIGHT_X0, COORD_BW) AND
                XCoordxDI < BallXxDI + to_unsigned(BROC_LIGHT_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(BROC_LIGHT_Y0, COORD_BW) AND
                YCoordxDI < BallYxDI + to_unsigned(BROC_LIGHT_Y1, COORD_BW)) THEN

                RedxSO <= BROC_R3;
                GreenxSO <= BROC_G3;
                BluexSO <= BROC_B3;
            END IF;

            ---------------------------------------------------------------------
            -- Stem (bottom)
            ---------------------------------------------------------------------
            IF (XCoordxDI >= BallXxDI + to_unsigned(BROC_STEM_X0, COORD_BW) AND
                XCoordxDI < BallXxDI + to_unsigned(BROC_STEM_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(BROC_STEM_Y0, COORD_BW) AND
                YCoordxDI < BallYxDI + to_unsigned(BROC_STEM_Y1, COORD_BW)) THEN

                RedxSO <= BROC_R4;
                GreenxSO <= BROC_G4;
                BluexSO <= BROC_B4;
            END IF;

        END IF; -- bounding box
    END PROCESS p_broccoli;

END ARCHITECTURE rtl;