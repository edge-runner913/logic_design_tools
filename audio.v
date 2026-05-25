`timescale 1ns / 1ps

module audio (
	input clk,
    input rst_n,
	input [15:0] Left_Data, Right_Data, // L:0 R:1
	output master_out, LR_out, sampling_out,
	output out
);
	reg [8:0] count; 
	reg [15:0] shift_reg;

	//clk_gen clk_gen_inst (
	//	.clk(clk),
	//	.rst_n(rst_n),
	//	.master_out(master_out),
	//	.LR_out(LR_out), // clk to load data
	//	.sampling_out(sampling_out)
	//);
	always @(posedge clk or negedge rst_n) begin
        if (!rst_n) count <= 0;
        else count <= count + 1;
    end

    assign master_out   = count[1]; // 25 MHz
    assign sampling_out = count[3]; // 6.25 MHz
    assign LR_out       = count[8]; // 25/128MHz 

	//edge_trigger L_edge (
	//	.signal_in(LR_out),
	//	.neg(0), // negedge
	//	.clk(clk),
	//	.rst_n(rst_n),
	//	.signal_out(Left_load)
	//);

	//edge_trigger R_edge (
	//	.signal_in(LR_out),
	//	.neg(1), // negedge
	//	.clk(clk),
	//	.rst_n(rst_n),
	//	.signal_out(Right_load)
	//);

	assign Left_load = (count[8:4] == 5'b0_0000); 
	assign Right_load = (count[8:4] == 5'b1_0000);

	wire sampling_edge = (count[3:0] == 4'b1111); // negedge of sampling_out

	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			shift_reg <= 16'b0;
		end else if (sampling_edge) begin
				 if (Left_load)  shift_reg <= Left_Data;
			else if (Right_load) shift_reg <= Right_Data;
			else 				 shift_reg <= shift_reg << 1; // LSB補0
		end
	end

	assign out = shift_reg[15]; // 輸出當前的最高位
endmodule
