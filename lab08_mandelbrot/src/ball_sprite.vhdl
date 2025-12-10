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

AARCHITECTURE rtl OF ball_sprite IS

    ---------------------------------------------------------------------------
    -- Potato sprite layout inside the 28×28 sprite
    -- (small oval-ish potato, centred)
    ---------------------------------------------------------------------------
    CONSTANT POT_BODY_X0   : NATURAL := 4;
    CONSTANT POT_BODY_X1   : NATURAL := 24;
    CONSTANT POT_BODY_Y0   : NATURAL := 8;
    CONSTANT POT_BODY_Y1   : NATURAL := 20;

    -- Top highlight patch
    CONSTANT POT_HI_X0     : NATURAL := 9;
    CONSTANT POT_HI_X1     : NATURAL := 18;
    CONSTANT POT_HI_Y0     : NATURAL := 9;
    CONSTANT POT_HI_Y1     : NATURAL := 13;

    -- Bottom shadow band
    CONSTANT POT_SHADOW_Y0 : NATURAL := 16;
    CONSTANT POT_SHADOW_Y1 : NATURAL := 20;

    -- Left and right side darkening
    CONSTANT POT_SIDE_L_X1 : NATURAL := 8;
    CONSTANT POT_SIDE_R_X0 : NATURAL := 20;

    -- A few small dark “eyes”
    CONSTANT POT_SPOT1_X0  : NATURAL := 10;
    CONSTANT POT_SPOT1_X1  : NATURAL := 12;
    CONSTANT POT_SPOT1_Y0  : NATURAL := 14;
    CONSTANT POT_SPOT1_Y1  : NATURAL := 16;

    CONSTANT POT_SPOT2_X0  : NATURAL := 15;
    CONSTANT POT_SPOT2_X1  : NATURAL := 17;
    CONSTANT POT_SPOT2_Y0  : NATURAL := 11;
    CONSTANT POT_SPOT2_Y1  : NATURAL := 13;

    CONSTANT POT_SPOT3_X0  : NATURAL := 18;
    CONSTANT POT_SPOT3_X1  : NATURAL := 20;
    CONSTANT POT_SPOT3_Y0  : NATURAL := 15;
    CONSTANT POT_SPOT3_Y1  : NATURAL := 17;

BEGIN

    ---------------------------------------------------------------------------
    -- Combinational potato drawing
    ---------------------------------------------------------------------------
    p_potato : PROCESS (
        XCoordxDI, YCoordxDI,
        BallXxDI, BallYxDI,
        BGRedxSI, BGGreenxSI, BGBluexSI
        )
    BEGIN
        -- Default: transparent → keep background
        RedxSO   <= BGRedxSI;
        GreenxSO <= BGGreenxSI;
        BluexSO  <= BGBluexSI;

        -------------------------------------------------------------------------
        -- Check bounding box of sprite (28x28 around BallX/BallY)
        -------------------------------------------------------------------------
        IF (XCoordxDI >= BallXxDI AND
            XCoordxDI <  BallXxDI + to_unsigned(BALL_WIDTH,  COORD_BW) AND
            YCoordxDI >= BallYxDI AND
            YCoordxDI <  BallYxDI + to_unsigned(BALL_HEIGHT, COORD_BW)) THEN

            ---------------------------------------------------------------------
            -- Main potato body (medium brown, small oval-ish area)
            ---------------------------------------------------------------------
            IF (XCoordxDI >= BallXxDI + to_unsigned(POT_BODY_X0, COORD_BW) AND
                XCoordxDI <  BallXxDI + to_unsigned(POT_BODY_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(POT_BODY_Y0, COORD_BW) AND
                YCoordxDI <  BallYxDI + to_unsigned(POT_BODY_Y1, COORD_BW)) THEN

                RedxSO   <= POT_R_MID;
                GreenxSO <= POT_G_MID;
                BluexSO  <= POT_B_MID;
            END IF;

            ---------------------------------------------------------------------
            -- Top highlight (light yellow-ish)
            ---------------------------------------------------------------------
            IF (XCoordxDI >= BallXxDI + to_unsigned(POT_HI_X0, COORD_BW) AND
                XCoordxDI <  BallXxDI + to_unsigned(POT_HI_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(POT_HI_Y0, COORD_BW) AND
                YCoordxDI <  BallYxDI + to_unsigned(POT_HI_Y1, COORD_BW)) THEN

                RedxSO   <= POT_R_LIGHT;
                GreenxSO <= POT_G_LIGHT;
                BluexSO  <= POT_B_LIGHT;
            END IF;

            ---------------------------------------------------------------------
            -- Bottom shadow band (darker brown)
            ---------------------------------------------------------------------
            IF (XCoordxDI >= BallXxDI + to_unsigned(POT_BODY_X0, COORD_BW) AND
                XCoordxDI <  BallXxDI + to_unsigned(POT_BODY_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(POT_SHADOW_Y0, COORD_BW) AND
                YCoordxDI <  BallYxDI + to_unsigned(POT_SHADOW_Y1, COORD_BW)) THEN

                RedxSO   <= POT_R_DARK;
                GreenxSO <= POT_G_DARK;
                BluexSO  <= POT_B_DARK;
            END IF;

            ---------------------------------------------------------------------
            -- Side darkening (left and right to make it more oval)
            ---------------------------------------------------------------------
            IF (XCoordxDI <  BallXxDI + to_unsigned(POT_SIDE_L_X1, COORD_BW) AND
                XCoordxDI >= BallXxDI + to_unsigned(POT_BODY_X0, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(POT_BODY_Y0, COORD_BW) AND
                YCoordxDI <  BallYxDI + to_unsigned(POT_BODY_Y1, COORD_BW)) THEN

                RedxSO   <= POT_R_DARK;
                GreenxSO <= POT_G_DARK;
                BluexSO  <= POT_B_DARK;
            END IF;

            IF (XCoordxDI >= BallXxDI + to_unsigned(POT_SIDE_R_X0, COORD_BW) AND
                XCoordxDI <  BallXxDI + to_unsigned(POT_BODY_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(POT_BODY_Y0, COORD_BW) AND
                YCoordxDI <  BallYxDI + to_unsigned(POT_BODY_Y1, COORD_BW)) THEN

                RedxSO   <= POT_R_DARK;
                GreenxSO <= POT_G_DARK;
                BluexSO  <= POT_B_DARK;
            END IF;

            ---------------------------------------------------------------------
            -- Small dark “eyes” on top of everything
            ---------------------------------------------------------------------
            IF (XCoordxDI >= BallXxDI + to_unsigned(POT_SPOT1_X0, COORD_BW) AND
                XCoordxDI <  BallXxDI + to_unsigned(POT_SPOT1_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(POT_SPOT1_Y0, COORD_BW) AND
                YCoordxDI <  BallYxDI + to_unsigned(POT_SPOT1_Y1, COORD_BW)) THEN

                RedxSO   <= POT_R_DARK;
                GreenxSO <= POT_G_DARK;
                BluexSO  <= POT_B_DARK;
            END IF;

            IF (XCoordxDI >= BallXxDI + to_unsigned(POT_SPOT2_X0, COORD_BW) AND
                XCoordxDI <  BallXxDI + to_unsigned(POT_SPOT2_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(POT_SPOT2_Y0, COORD_BW) AND
                YCoordxDI <  BallYxDI + to_unsigned(POT_SPOT2_Y1, COORD_BW)) THEN

                RedxSO   <= POT_R_DARK;
                GreenxSO <= POT_G_DARK;
                BluexSO  <= POT_B_DARK;
            END IF;

            IF (XCoordxDI >= BallXxDI + to_unsigned(POT_SPOT3_X0, COORD_BW) AND
                XCoordxDI <  BallXxDI + to_unsigned(POT_SPOT3_X1, COORD_BW) AND
                YCoordxDI >= BallYxDI + to_unsigned(POT_SPOT3_Y0, COORD_BW) AND
                YCoordxDI <  BallYxDI + to_unsigned(POT_SPOT3_Y1, COORD_BW)) THEN

                RedxSO   <= POT_R_DARK;
                GreenxSO <= POT_G_DARK;
                BluexSO  <= POT_B_DARK;
            END IF;

        END IF; -- bounding box
    END PROCESS p_potato;

END ARCHITECTURE rtl;
