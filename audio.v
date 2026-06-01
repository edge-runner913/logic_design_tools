`timescale 1ns / 1ps

module audio (
	input clk,
    input rst_n,
	input [13:0] note_L, note_R, // 14-bit input to select the note
	input [3:0] sound_control, // Sound control input
	output master_out, LR_out, sampling_out,
    output audio_out
);

	wire out_L, out_R;
	sound_gen gen_left (
		.clk(clk),
		.rst_n(rst_n),
		.note(note_L),
		.out(out_L)
	);

	// 右聲道獨立的發聲器
	sound_gen gen_right (
		.clk(clk),
		.rst_n(rst_n),
		.note(note_R),
		.out(out_R)
	);

	reg [8:0] count; 
	reg [15:0] shift_reg;
	wire [15:0] sound_level = 16'h0800 * sound_control; 
	wire [15:0] Left_Data  = (note_L == 14'b0) ? 16'd0 : (out_L) ? sound_level : (~sound_level + 1);
	wire [15:0] Right_Data = (note_R == 14'b0) ? 16'd0 : (out_R) ? sound_level : (~sound_level + 1);

	always @(posedge clk or negedge rst_n) begin
        if (!rst_n) count <= 0;
        else count <= count + 1;
    end

    assign master_out   = count[1]; // 25 MHz
    assign sampling_out = count[3]; // 6.25 MHz
    assign LR_out       = count[8]; // 25/128MHz 

	wire Left_load = (count[8:4] == 5'b0_0000); 
	wire Right_load = (count[8:4] == 5'b1_0000);

	wire sampling_edge = (count[3:0] == 4'b1111); // negedge of sampling_out

	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			shift_reg <= 16'b0;
		end else if (sampling_edge) begin
			if (Left_load)  begin
				shift_reg <= Left_Data;
			end else if (Right_load) begin
				shift_reg <= Right_Data;
			end else begin
				shift_reg <= shift_reg << 1; // LSB補0
			end
		end
	end

	assign audio_out = shift_reg[15]; // 輸出當前的最高位
endmodule
