//`timescale 1ns / 1ps

program automatic test(router_io rtr_io);
    bit [3:0] sa[0:15];
    bit [3:0] da[0:15];
    logic [7:0] payload[0:15][$];
    logic [7:0] pkt2cmp_payload[0:15][$];
    
    initial begin
        reset();
        gen();
        fork
            send();
            #65 recv();
        join 
        check(); 
    end
    
    task reset();
        $display("reset() starts here");
        rtr_io.reset_n = 1'b0;
        rtr_io.frame_n = 16'hffff;
        rtr_io.valid_n = 16'hffff;
        #10 rtr_io.reset_n = 1'b1;
        #150 
        $display("reset() finishes here");
    endtask
    
    task gen();
        integer i, j;
        $display("gen() starts here");
        // define source address
        for(i=0; i<16; i=i+1) begin
            sa[i] = i;
        end
        // generate packets
        for(i=0; i<16; i=i+1) begin
            payload[i].delete();
            repeat(4) payload[i].push_back($urandom);
            for(j=0; j<4; j=j+1) begin
                $display("payload[%0d][%0d]: %0d", i, j, payload[i][j]);
            end
        end
        // *********************** testcase 1: 0->0, 1->1 ***********************
        // define destination address
        da[0] = 0;
        da[1] = 1;
        // *********************** testcase 2: 2->3, 3->3, 4->3, 5->3 ***********************
        da[2] = 3;
        da[3] = 3;
        da[4] = 3;
        da[5] = 3;
        // *********************** testcase 3: 6->7, 7->6, 8->9, 9->8 ***********************
        da[6] = 7;
        da[7] = 6;
        da[8] = 9;
        da[9] = 8;       
        // *********************** testcase 4: 10->10 | 11->12, 12->12, 13->12 | 14->15, 15->14 ***********************
        da[10] = 10;
        da[11] = 12;
        da[12] = 12;
        da[13] = 12;
        da[14] = 15;
        da[15] = 14;
        $display("gen() finishes here");
    endtask
    
    task send();
        $display("send() starts here");
        // drive din here
        fork
            // drive port 0
            begin
                send_addrs(0);
                send_pad(0);
                send_payload(0);
            end
            // drive port 1
            begin
                send_addrs(1);
                send_pad(1);
                send_payload(1);
            end
            // drive port 2
            begin
                #100;
                send_addrs(2);
                send_pad(2);
                send_payload(2);
            end
            // drive port 3
            begin
                send_addrs(3);
                send_pad(3);
                send_payload(3);
            end
            // drive port 4
            begin
                send_addrs(4);
                send_pad(4);
                send_payload(4);
            end
            // drive port 5
            begin
                send_addrs(5);
                send_pad(5);
                send_payload(5);
            end
            // drive port 6
            begin
                send_addrs(6);
                send_pad(6);
                send_payload(6);
            end
            // drive port 7
            begin
                send_addrs(7);
                send_pad(7);
                send_payload(7);
            end
            // drive port 8
            begin
                send_addrs(8);
                send_pad(8);
                send_payload(8);
            end
            // drive port 9
            begin
                send_addrs(9);
                send_pad(9);
                send_payload(9);
            end
            // drive port 10
            begin
                send_addrs(10);
                send_pad(10);
                send_payload(10);
            end
            // drive port 11
            begin
                #200;
                send_addrs(11);
                send_pad(11);
                send_payload(11);
            end
            // drive port 12
            begin
                send_addrs(12);
                send_pad(12);
                send_payload(12);
            end
            // drive port 13
            begin
                send_addrs(13);
                send_pad(13);
                send_payload(13);
            end
            // drive port 14
            begin
                send_addrs(14);
                send_pad(14);
                send_payload(14);
            end
            // drive port 15
            begin
                send_addrs(15);
                send_pad(15);
                send_payload(15);
            end
        join
        $display("send() finishes here");
    endtask
    
    task send_addrs(integer port_num);
        integer i;
        $display("[port %0d]: send_addrs() starts here", port_num);
        #10 rtr_io.frame_n[port_num] = 1'b0;
        rtr_io.valid_n[port_num] = 1'bx;
        for(i=0; i<4; i=i+1) begin
            rtr_io.din[sa[port_num]] = da[port_num][i];
            #10;
        end
        rtr_io.valid_n[sa[port_num]] = 1'b1;
        $display("[port %0d]: send_addrs() finishes here", port_num);
    endtask
    
    task send_pad(integer port_num);
        integer i;
        $display("[port %0d]: send_pad() starts here", port_num);
        #10 if(!rtr_io.grant_out[da[port_num] * 16 + sa[port_num]]) begin
            rtr_io.din[sa[port_num]] = 1'b1;
        end
        $display("[port %0d]: send_pad() finishes here", port_num);
    endtask
    
    task send_payload(integer port_num);
        // write loop to send 8 bit payload
        integer i, j, k;
        $display("[port %0d]: send_payload() starts here", port_num);
        
        for(i=0; i<4; i=i+1) begin
            for(j=0; j<8; j=j+1) begin
                if(!rtr_io.grant_out[da[port_num] * 16 + sa[port_num]]) begin
                    rtr_io.din[sa[port_num]] = 1'b1;
                    rtr_io.valid_n[sa[port_num]] = 1'b1;
                end
                else begin
                    rtr_io.din[sa[port_num]] = payload[port_num][i][j];
                    rtr_io.valid_n[sa[port_num]] = 1'b0;
                end
                #10;
            end
        end
        $display("[port %0d]: send_payload() finishes here", port_num);
    endtask
    
    task recv();
        get_payload();
    endtask;
    
    task get_payload();
        // store each 8-bit data into pkt2cmp_payload[$]
        logic [7:0] data_out[0:15];
        integer i, j, k, h;
        $display("get_payload() starts here", $time);
        for(i=0; i<4; i=i+1) begin
            for(j=0; j<8; j=j+1) begin
                for(k=0; k<16; k=k+1) begin
                    data_out[k][j] = rtr_io.dout[k];
                end
                #10;
            end
            for(h=0; h<16; h=h+1) begin
                pkt2cmp_payload[h].push_back(data_out[h]);
            end
        end
        $display("get_payload() finishes here");
    endtask
    
    function bit compare(logic[7:0] payload[$], logic[7:0] pkt2cmp_payload[$]);
        // compare data in payload[$] and pkt2cmp_payload[$] to verify that the payload received correctly
        integer i;
        for (i =0; i<payload.size(); i=i+1) begin
            if (payload[i]!= pkt2cmp_payload[i]) begin
                compare = 1'b1; // return 1 if FAILED
                break;
            end
            else begin
                compare = 1'b0;
            end
        end
    endfunction 
    
    task check();
        integer i, j;
        if(compare(payload[0], pkt2cmp_payload[0]) || compare(payload[1], pkt2cmp_payload[1])) begin
            // debug
            $display("[ERROR]: FAILED Testcase 1: Received data are NOT MATCHED with sent data");
            $finish;
        end
        else begin
            $display("Testcase 1: PASSED");
        end
        if(compare(payload[3], pkt2cmp_payload[3])) begin
            $display("[ERROR]: FAILED Testcase 2: Received data are NOT MATCHED with sent data");
            $finish;
        end
        else begin
            $display("Testcase 2: PASSED");
        end
        if(compare(payload[6], pkt2cmp_payload[7]) || compare(payload[7], pkt2cmp_payload[6])) begin
            $display("[ERROR]: FAILED Testcase 3: Received data are NOT MATCHED with sent data");
            $finish;
        end
        else begin
            $display("Testcase 3: PASSED");
        end
        if(compare(payload[10], pkt2cmp_payload[10]) || compare(payload[12], pkt2cmp_payload[12]) 
        || compare(payload[14], pkt2cmp_payload[15]) || compare(payload[15], pkt2cmp_payload[14])) begin
            $display("[ERROR]: FAILED Testcase 4: Received data are NOT MATCHED with sent data");
            $finish;
        end
        else begin
            $display("Testcase 4: PASSED");
        end
        // if check is successful, print message indicating number of packets successfully checked
        for(i=0; i<16; i=i+1) begin
            payload[i].delete();
            repeat(4) payload[i].push_back($urandom);
            for(j=0; j<4; j=j+1) begin
                $display("pkt2cmp_payload[%0d][%0d]: %0d", i, j, pkt2cmp_payload[i][j]);
            end
        end
        $display("ALL PASSED: Received packets are IDENTICAL with sent packets");
        $finish;
    endtask 

endprogram
