`timescale 1ns/1ps
module sync_fifo(
    input logic clk,
    input logic rst,
    input logic wr_en,
    input logic rd_en,
    input logic [7:0] din,
    output logic [7:0] dout,
    output logic full,
    output logic empty
);
    logic [7:0] mem [0:15];
    logic [3:0] wr_ptr;
    logic [3:0] rd_ptr;
    logic [4:0] occp;

    always_ff @(posedge clk) begin
        if(rst) begin
            wr_ptr <= 4'd0;
            rd_ptr <= 4'd0;
            occp <= 5'd0;
            dout <= 8'd0;
        end
        else begin
            //write operation
            if(wr_en && (!full || (full && rd_en) )) begin
                mem[wr_ptr] <= din;
                wr_ptr <= wr_ptr + 1'b1;
                if(!rd_en || empty) begin
                    occp <= occp + 1'b1;
                end
            end
            //read operation
            if(rd_en && !empty) begin
                dout <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
                if(!wr_en || full) begin
                    occp <= occp - 1'b1;
                end
            end
        end
    end
    //full and empty logic
    assign full = (occp == 5'b10000) ? 1'b1 : 1'b0;
    assign empty = (occp == 5'b00000) ? 1'b1 : 1'b0;
endmodule