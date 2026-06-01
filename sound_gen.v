`timescale 1ns / 1ps

`define COUNT_START 1 
`define do 262
`define re 293
`define mi 330
`define fa 349
`define so 392
`define la 440
`define si 493

`define DO 524
`define RE 586
`define MI 660
`define FA 698
`define SO 784
`define LA 880
`define SI 986

module sound_gen (
	input clk,
    input rst_n,
	input [13:0] note, // 14-bit input to select the note
    output reg out
);

	reg [17:0] counter; // 512 bits

	wire do_select = note == 14'b00000000000001 && counter >= 50_000_000/`do;
	wire re_select = note == 14'b00000000000010 && counter >= 50_000_000/`re;
	wire mi_select = note == 14'b00000000000100 && counter >= 50_000_000/`mi;
	wire fa_select = note == 14'b00000000001000 && counter >= 50_000_000/`fa;
	wire so_select = note == 14'b00000000010000 && counter >= 50_000_000/`so;
	wire la_select = note == 14'b00000000100000 && counter >= 50_000_000/`la;
	wire si_select = note == 14'b00000001000000 && counter >= 50_000_000/`si;

	wire DO_select = note == 14'b00000010000000 && counter >= 50_000_000/`DO;
	wire RE_select = note == 14'b00000100000000 && counter >= 50_000_000/`RE;
	wire MI_select = note == 14'b00001000000000 && counter >= 50_000_000/`MI;
	wire FA_select = note == 14'b00010000000000 && counter >= 50_000_000/`FA;
	wire SO_select = note == 14'b00100000000000 && counter >= 50_000_000/`SO;
	wire LA_select = note == 14'b01000000000000 && counter >= 50_000_000/`LA;
	wire SI_select = note == 14'b10000000000000 && counter >= 50_000_000/`SI;

	always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            counter <= `COUNT_START;
			out <= 0;
		end else if (
			do_select || 
			re_select || 
			mi_select || 
			fa_select || 
			so_select || 
			la_select || 
			si_select ||

			DO_select ||
			RE_select ||
			MI_select ||
			FA_select ||
			SO_select ||
			LA_select || 
			SI_select
		) begin
			counter <= `COUNT_START;
			out <= ~out; 
        end else begin
            counter <= counter + 1;
        end 
    end
endmodule