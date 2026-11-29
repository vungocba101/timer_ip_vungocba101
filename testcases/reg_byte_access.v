task run_test;
    reg[31:0] rdata;
    reg[3:0] strb_seq [0:5];
    reg[31:0] wdata_32 [0:5];
    reg[31:0] exp_tdr [0:5];
    reg[31:0] exp_tcmp [0:5];
    reg[31:0] wdata_lb [0:5];
    reg[31:0] exp_lb [0:5];
    integer i;
    integer err_cnt;
    begin
        err_cnt = 0;

        strb_seq[0] = 4'h1; strb_seq[1] = 4'h2; strb_seq[2] = 4'h4;
        strb_seq[3] = 4'h8; strb_seq[4] = 4'h3; strb_seq[5] = 4'hc;

        //data & exp cho TDR0, TDR1
        wdata_32[0] = 32'h1111_1111; exp_tdr[0] = 32'h0000_0011; exp_tcmp[0] = 32'hffff_ff11;
        wdata_32[1] = 32'h2222_2222; exp_tdr[1] = 32'h0000_2211; exp_tcmp[1] = 32'hffff_2211;
        wdata_32[2] = 32'h3333_3333; exp_tdr[2] = 32'h0033_2211; exp_tcmp[2] = 32'hff33_2211;
        wdata_32[3] = 32'h4444_4444; exp_tdr[3] = 32'h4433_2211; exp_tcmp[3] = 32'h4433_2211;
        wdata_32[4] = 32'h5555_5555; exp_tdr[4] = 32'h4433_5555; exp_tcmp[4] = 32'h4433_5555;
        wdata_32[5] = 32'h6666_6666; exp_tdr[5] = 32'h6666_5555; exp_tcmp[5] = 32'h6666_5555;

        //data & exp cho TIER, THCSR
        wdata_lb[0] = 32'h1111_1111; exp_lb[0] = 32'h0000_0001;
        wdata_lb[1] = 32'h2222_2222; exp_lb[1] = 32'h0000_0001;
        wdata_lb[2] = 32'h3333_3333; exp_lb[2] = 32'h0000_0001;
        wdata_lb[3] = 32'h4444_4444; exp_lb[3] = 32'h0000_0001;
        wdata_lb[4] = 32'h6666_6666; exp_lb[4] = 32'h0000_0000;
        wdata_lb[5] = 32'h7777_7777; exp_lb[5] = 32'h0000_0000;

        $display("========================================================");
        $display("START TEST: reg_byte_access");
        $display("========================================================");

        //TCR
        //pstrb = 0x1
        write(ADDR_TCR, 32'hffff_ffff, 4'h1);
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0103) begin
            $display("[FAIL] TCR step 1: exp=00000103, act=%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCR step 1 -> %08h",rdata);
        //clear TCR ve 0
        write(ADDR_TCR, 32'h0000_0102, 4'hf);
        write(ADDR_TCR, 32'h0000_0000, 4'hf);

        //pstrb = 0x2
        write(ADDR_TCR, 32'hffff_f5ff, 4'h2);
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0500) begin
            $display("[FAIL] TCR step 2: exp=00000500, act=%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCR step 2 -> %08h",rdata);
        write(ADDR_TCR, 32'h0, 4'hf);

        //pstrb = 0x4
        write(ADDR_TCR, 32'hffff_ffff, 4'h4);
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TCR step 3: exp=00000000, act=%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCR step 3 -> %08h",rdata);

        //pstrb = 0x8
        write(ADDR_TCR, 32'hffff_ffff, 4'h8);
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TCR step 4: exp=00000000, act=%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCR step 4 -> %08h",rdata);

        //pstrb = 0x3
        write(ADDR_TCR, 32'h5555_5555, 4'h3);
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0501) begin
            $display("[FAIL] TCR step 5: exp=00000501, act=%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCR step 5 -> %08h",rdata);

        //pstrb = 0xC
        write(ADDR_TCR, 32'hffff_ffff, 4'hc);
        read(ADDR_TCR, rdata);
        if(rdata !== 32'h0000_0501) begin
            $display("[FAIL] TCR step 6: exp=00000501, act=%08h",rdata);
            err_cnt = err_cnt + 1;
        end
        else
            $display("[PASS] TCR step 6 -> %08h",rdata);

        //tat timer_en & xoa TDR0/TDR1 ve 0 truoc khi test TDR0/TDR1
        write(ADDR_TCR, 32'h0000_0500, 4'hf);
        write(ADDR_TCR, 32'h0, 4'hf);
        write(ADDR_TDR0, 32'h0, 4'hf);
        write(ADDR_TDR1, 32'h0, 4'hf);

        //TDR0
        for(i=0; i<6; i=i+1) begin
            write(ADDR_TDR0, wdata_32[i], strb_seq[i]);
            read(ADDR_TDR0, rdata);
            if(rdata !== exp_tdr[i]) begin
                $display("[FAIL] TDR0 step %0d (strb=%h): exp=%08h, act=%08h",i+1, strb_seq[i], exp_tdr[i], rdata);
                err_cnt=err_cnt+1;
            end
            else
                $display("[PASS] TDR0 step %0d (strb=%h) -> %08h",i+1, strb_seq[i],rdata);
        end

        //TDR1
        for(i=0; i<6; i=i+1) begin
            write(ADDR_TDR1, wdata_32[i], strb_seq[i]);
            read(ADDR_TDR1, rdata);
            if(rdata !== exp_tdr[i]) begin
                $display("[FAIL] TDR1 step %0d (strb=%h): exp=%08h, act=%08h",i+1, strb_seq[i], exp_tdr[i], rdata);
                err_cnt=err_cnt+1;
            end
            else
                $display("[PASS] TDR1 step %0d (strb=%h) -> %08h",i+1, strb_seq[i],rdata);
        end

        //TCMP0
        for(i=0; i<6; i=i+1) begin
            write(ADDR_TCMP0, wdata_32[i], strb_seq[i]);
            read(ADDR_TCMP0, rdata);
            if(rdata !== exp_tcmp[i]) begin
                $display("[FAIL] TCMP0 step %0d (strb=%h): exp=%08h, act=%08h",i+1, strb_seq[i], exp_tdr[i], rdata);
                err_cnt=err_cnt+1;
            end
            else
                $display("[PASS] TCMP0 step %0d (strb=%h) -> %08h",i+1, strb_seq[i],rdata);
        end

        //TCMP1
        for(i=0; i<6; i=i+1) begin
            write(ADDR_TCMP1, wdata_32[i], strb_seq[i]);
            read(ADDR_TCMP1, rdata);
            if(rdata !== exp_tcmp[i]) begin
                $display("[FAIL] TCMP1 step %0d (strb=%h): exp=%08h, act=%08h",i+1, strb_seq[i], exp_tdr[i], rdata);
                err_cnt=err_cnt+1;
            end
            else
                $display("[PASS] TCMP1 step %0d (strb=%h) -> %08h",i+1, strb_seq[i],rdata);
        end

        //TIER
        for(i=0; i<6; i=i+1) begin
            write(ADDR_TIER, wdata_lb[i], strb_seq[i]);
            read(ADDR_TIER, rdata);
            if(rdata !== exp_lb[i]) begin
                $display("[FAIL] TIER step %0d (strb=%h): exp=%08h, act=%08h",i+1, strb_seq[i], exp_lb[i], rdata);
                err_cnt=err_cnt+1;
            end
            else
                $display("[PASS] TIER step %0d (strb=%h) -> %08h",i+1, strb_seq[i],rdata);
        end

        //TISR
        //assert interrupt (luc nay TDR0/1 == TCMP0/1 == 6666_5555 ->
        //int_st da len 1)
        //Doi TDR0 ve 0 de count != tcmp, nhung int_st van giu 1
        repeat(2) @(posedge sys_clk);
        write(ADDR_TDR0, 32'h0, 4'hf);

        //pstrb = 0x2, 0x4, 0x8, 0xC ghi 0xffff_ffff -> int_st phai
        //giu 1
        write(ADDR_TISR, 32'hffff_ffff, 4'h2);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0001) begin
            $display("[FAIL] TISR step 2 (strb=2): exp=1, act=%08h",rdata);
            err_cnt=err_cnt+1;
        end
        else
            $display("[PASS] TISR step 2 (strb=2) -> %08h",rdata);

        write(ADDR_TISR, 32'hffff_ffff, 4'h4);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0001) begin
            $display("[FAIL] TISR step 3 (strb=4): exp=1, act=%08h",rdata);
            err_cnt=err_cnt+1;
        end
        else
            $display("[PASS] TISR step 3 (strb=4) -> %08h",rdata);

        write(ADDR_TISR, 32'hffff_ffff, 4'h8);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0001) begin
            $display("[FAIL] TISR step 4 (strb=8): exp=1, act=%08h",rdata);
            err_cnt=err_cnt+1;
        end
        else
            $display("[PASS] TISR step 4 (strb=8) -> %08h",rdata);

        write(ADDR_TISR, 32'hffff_ffff, 4'hc);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0001) begin
            $display("[FAIL] TISR step 5 (strb=c): exp=1, act=%08h",rdata);
            err_cnt=err_cnt+1;
        end
        else
            $display("[PASS] TISR step 5 (strb=c) -> %08h",rdata);

        //pstrb = 0x1, write 0x1 -> int_st bi xoa ve 0
        write(ADDR_TISR, 32'h0000_0001, 4'h1);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TISR step 6 (strb=1): exp=0, act=%08h",rdata);
            err_cnt=err_cnt+1;
        end
        else
            $display("[PASS] TISR step 6 (strb=1) -> %08h",rdata);

        //assert interrupt lan nua roi doi TDR0 ve 0
        write(ADDR_TDR0, 32'h6666_5555, 4'hf);
        repeat(2) @(posedge sys_clk);
        write(ADDR_TDR0, 32'h0, 4'hf);

        //pstrb = 0x3, write 0x1 -> int_st bi xoa ve 0
        write(ADDR_TISR, 32'h0000_0001, 4'h3);
        read(ADDR_TISR, rdata);
        if(rdata !== 32'h0000_0000) begin
            $display("[FAIL] TISR step 8 (strb=3): exp=0, act=%08h",rdata);
            err_cnt=err_cnt+1;
        end
        else
            $display("[PASS] TISR step 8 (strb=3) -> %08h",rdata);

        //THCSR
        for(i=0; i<6; i=i+1) begin
            write(ADDR_THCSR, wdata_lb[i], strb_seq[i]);
            read(ADDR_THCSR, rdata);
            if(rdata !== exp_lb[i]) begin
                $display("[FAIL] THCSR step %0d (strb=%h): exp=%08h, act=%08h",i+1, strb_seq[i], exp_lb[i], rdata);
                err_cnt=err_cnt+1;
            end
            else
                $display("[PASS] THCSR step %0d (strb=%h) -> %08h",i+1, strb_seq[i],rdata);
        end

        $display("========================================================");
        if(err_cnt == 0)
            $display("Test_result PASSED");
        else begin
            $display("Total errors = %0d",err_cnt);
            $display("Test_result FAILED");
        end
        $display("========================================================");
    end
endtask
