MODULE Module1
    CONST robtarget pHome:=[[1135,0,1320.8],[0,0,1,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget pPick:=[[65,-1300,911],[0,0,1,0],[-1,0,-1,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget pPlace:=[[1550,300,335],[0,0,1,0],[0,0,0,0],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    
    CONST num XSpacing := 150;
    CONST num YSpacing := 150;
    CONST num ZSpacing := 100;
    CONST num TravelHeight := 450;
    !***********************************************************
    !
    ! Module:  Module1
    !
    ! Description:
    !   <Insert description here>
    !
    ! Author: ev9498
    !
    ! Version: 1.0
    !
    !***********************************************************
    
    
    !***********************************************************
    !
    ! Procedure main
    !
    !   This is the entry point of your program
    !
    !***********************************************************

PROC main()

    VAR num Rotation;
    VAR num OperatorChoice;
    VAR num BlockCount := 0;
    VAR num TotalBlocks := 0;
    VAR num PalletCount := 0;

    SetDO doGrip,0;
    SetDO doSource,0;
    SetDO doStoreBox,0;
    SetDO doSink,0;

    MoveJ pHome,v500,fine,Servo\WObj:=wobj0;

    TPErase;
    TPWrite "Automated Palletizing System";

    TPReadFK OperatorChoice,"Start palletizing system?","START",stEmpty,stEmpty,stEmpty,"CANCEL";

    IF OperatorChoice = 1 THEN

        WHILE TRUE DO

            BlockCount := 0;

            TPWrite "New pallet started";

            FOR y FROM 0 TO 1 DO
                FOR x FROM 0 TO 1 DO
                    FOR z FROM 0 TO 2 DO

                        IF z MOD 2 = 0 THEN
                            Rotation := 0;
                        ELSE
                            Rotation := 90;
                        ENDIF

                        Path_10 x*XSpacing,
                                y*YSpacing,
                                z*ZSpacing,
                                Rotation;

                        BlockCount := BlockCount+1;
                        TotalBlocks := TotalBlocks+1;

                        TPWrite "Blocks on pallet: "
                            \Num:=BlockCount;

                    ENDFOR
                ENDFOR
            ENDFOR

            PalletCount := PalletCount+1;

            TPWrite "Pallet completed!";
            TPWrite "Completed pallets: "\Num:=PalletCount;
            TPWrite "Total blocks placed: "\Num:=TotalBlocks;

            WaitTime 5;

            SetDO doSink,1;
            WaitTime 0.5;
            SetDO doSink,0;

            TPWrite "Pallet cleared";

            WaitTime 1;

        ENDWHILE

    ELSE

        TPWrite "Operation cancelled";

    ENDIF

ENDPROC


    PROC Path_10(num XOffset,num YOffset,num StackHeight,num Rotation)

        ! Generate a new box only if one is not ready
        IF diPartReady = 0 THEN
        SetDO doSource,1;
        WaitTime 0.2;
        SetDO doSource,0;
        ENDIF

        ! Wait for the conveyor sensor
        WaitDI diPartReady,1;

        ! Approach the box
        MoveJ Offs(pPick,0,0,100),v500,fine,Servo\WObj:=wobj0;
        MoveL pPick,v500,fine,Servo\WObj:=wobj0;

        ! Attach the box
        SetDO doGrip,1;
        WaitTime 0.5;

        ! Lift the box
        MoveL Offs(pPick,0,0,100),v500,fine,Servo\WObj:=wobj0;

        ! Travel to the pallet
        MoveJ pHome,v500,fine,Servo\WObj:=wobj0;

        ! Move above all completed towers
        MoveJ RelTool(Offs(pPlace,XOffset,YOffset,TravelHeight),0,0,0\Rz:=Rotation),v500,fine,Servo\WObj:=wobj0;

        ! Descend vertically
        MoveL RelTool(Offs(pPlace,XOffset,YOffset,StackHeight),0,0,0\Rz:=Rotation),v100,fine,Servo\WObj:=wobj0;

        ! Release the box
        SetDO doGrip,0;
        WaitTime 0.5;

        ! Store the box in the pallet queue
        SetDO doStoreBox,1;
        WaitTime 0.2;
        SetDO doStoreBox,0;
        
        ! Retract above all towers
        MoveL RelTool(Offs(pPlace,XOffset,YOffset,TravelHeight),0,0,0\Rz:=Rotation),v500,fine,Servo\WObj:=wobj0;

        ! Return home
        MoveJ pHome,v500,fine,Servo\WObj:=wobj0;


    ENDPROC

ENDMODULE