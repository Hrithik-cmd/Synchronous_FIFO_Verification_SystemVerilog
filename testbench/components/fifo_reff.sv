class fifo_reff;
    transaction tr;
    transaction exp_tr;
    bit [7:0] prev_dout;
    bit [7:0] data_queue[$];
    mailbox #(transaction) mon_reff;
    mailbox #(transaction) reff_scb;
    function new(
        mailbox #(transaction) mon_reff,
        mailbox #(transaction) reff_scb
    );
        this.mon_reff = mon_reff;
        this.reff_scb = reff_scb;
    endfunction
    task run();
        forever begin
            mon_reff.get(tr);
            exp_tr = new();

            if(tr.rst) begin
                data_queue.delete();
                prev_dout = 8'd0;
            end
            else begin
                //read before write to avoid overflow of queue due to unbound queue
                if(tr.rd_en && (data_queue.size() != 0)) begin
                    prev_dout = data_queue.pop_front();
                end
                //write
                if((tr.wr_en && (data_queue.size() != 16) || data_queue.size() == 16 && tr.rd_en)) begin
                    data_queue.push_back(tr.din);
                end
            end

            exp_tr.empty = (data_queue.size() == 0) ? 1'b1 : 1'b0;
            exp_tr.full = (data_queue.size() == 16) ? 1'b1 : 1'b0;
            
            exp_tr.dout = prev_dout;
            reff_scb.put(exp_tr);
        end
    endtask
endclass