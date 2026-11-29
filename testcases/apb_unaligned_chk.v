task run_test;
    reg[31:0] rdata;
    reg[11:0] base_addr [0:7];
    reg[31:0] exp_data [0:7];
    reg[11:0] unaligned_addr;
    integer i;
    integer offset;
    integer err_cnt;
    begin
        err_cnt = 0;

        $display("========================================================");
        $display("START TEST: apb_unaligned_chk");
        $display("========================================================");

        reset;

        //giu TCR.timer_en=0 de counter khong tu tang lam doi TDR0/1
        base_addr[0] = ADDR_TCR; exp_data[0] = 32'h0000_0302; //div_val=3, div_en=1, timer_en=0
        base_addr[1] = ADDR_TDR0; exp_data[1] = 32'h1234_5678;
        base_addr[2] = ADDR_TDR1; exp_data[2] = 32'h0abc_def0;
        base_addr[3] = ADDR_TCMP0; exp_data[3] = 32'ha5a5_5a5a;
        base_addr[4] = ADDR_TCMP1; exp_data[4] = 32'h5a5a_a5a5;
        base_addr[5] = ADDR_TIER; exp_data[5] = 32'h0000_0001;
        base_addr[6] = ADDR_TISR; exp_data[6] = 32'h0000_0000; //RW1C, mac dinh 0
        base_addr[7] = ADDR_THCSR; exp_data[7] = 32'h0000_0001; //halt_req=1

        //nap gia tri khoi tao vao 8 thanh ghi
        for(i=0; i<8; i=i+1) begin
            write(base_addr[i], exp_data[i], 4'hf);
        end

        //xac nhan gia tri khoi tao truoc khi chay
        for(i=0; i<8; i=i+1) begin
            read(base_addr[i], rdata);
            if(rdata !== exp_data[i]) begin
                $display("[ERROR] Init check failed at addr 0x%03h: exp=0x%08h, got=0x%08h",base_addr[i], exp_data[i],rdata);
                err_cnt=err_cnt+1;
            end
        end

        //test unaligned write & read tren ca 8 thanh ghi
        for(i=0; i<8; i=i+1) begin
            for(offset=1; offset<=3; offset=offset+1) begin
                unaligned_addr = base_addr[i] + offset;

                write(unaligned_addr, 32'hffff_ffff, 4'hf);
                write(unaligned_addr, 32'h0000_0000, 4'hf);
                write(unaligned_addr, 32'h5555_aaaa, 4'hf);

                read(unaligned_addr, rdata);
                if(rdata !== 32'h0) begin
                    $display("[ERROR] Unaligned read RAZ failed at addr 0x%03h: exp=0x00000000, got=0x%08h",unaligned_addr,rdata);
                    err_cnt=err_cnt+1;
                end
            end

            read(base_addr[i], rdata);
            if(rdata !== exp_data[i]) begin
                $display("[ERROR] Register modified unaligned access at addr 0x%03h: exp=0x%08h, got=0x%08h",base_addr[i],exp_data[i],rdata);
                err_cnt=err_cnt+1;
            end
        end
        read(base_addr[i], rdata);
        if(rdata !== exp_data[i]) begin
            $display("[ERROR] Register modified unaligned access at addr 0x%03h: exp=0x%08h, got=0x%08h",base_addr[i],exp_data[i],rdata);
            err_cnt=err_cnt+1;
        end
    end

    //test unaligned write voi byte strobe tren TDR0
    write(ADDR_TDR0+12'h1, 32'hdead_beef, 4'h1);
    write(ADDR_TDR0+12'h2, 32'hdead_beef, 4'h2);
    write(ADDR_TDR0+12'h3, 32'hdead_beef, 4'h4);
    write(ADDR_TDR0+12'h3, 32'hdead_beef, 4'h8);

    read(ADDR_TDR0, rdata);
    if(rdata !== exp_data[1]) begin
        $display("[ERROR] TDR0 modified after partial-pstrb unaligned write: exp=0x00000000, got=0x%08h",exp_data[1],rdata);
        err_cnt=err_cnt+1;
    end

    //test unaligned acces tai vung dia chi reserved
    for(offset=1; offset<=3; offset=offset+1) begin
        unaligned_addr = 12'h020 + offset;
        write(unaligned_addr, 32'hffff_ffff, 4'hf);
        read(unaligned_addr, rdata);
        if(rdata !== 32'h0) begin
            $display("[ERROR] Reserved unaligned read failed at addr 0x%03h: exp=0x00000000, got=0x%08h",unaligned_addr,rdata);
            err_cnt=err_cnt+1;
        end

        unaligned_addr = 12'hffc + offset;
        write(unaligned_addr, 32'hffff_ffff, 4'hf);
        read(unaligned_addr, rdata);
        if(rdata !== 32'h0) begin
            $display("[ERROR] Reserved unaligned read failed at addr 0x%03h: exp=0x00000000, got=0x%08h",unaligned_addr,rdata);
            err_cnt=err_cnt+1;
        end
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
