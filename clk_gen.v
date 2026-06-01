`timescale 1ns / 1ps

// square wave generator for 25MHz
module clk_gen (
	input clk,
    input rst_n,
    output master_out, LR_out, sampling_out
);
	reg [8:0] counter; // 512 bits
	always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            counter <= 0;
        end else begin
            counter <= counter + 1;
        end 
    end

	assign master_out = counter[1];   // 直接使用 counter 的第2位來產生 25MHz 的方波
	assign LR_out = counter[8]; 	  // 直接使用 counter 的第9位來產生 25/128MHz 的方波
	assign sampling_out = counter[3]; // 直接使用 counter 的第4位來產生 6.25(100/16) 的方波
endmodule