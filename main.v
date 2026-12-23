module main (
    input sw_1,
    input sw_2,
    input sw_3,
    input sw_4,

    output led_1,
    output led_2,
    output led_3,
    output led_4,

    output led_1_en,
    output led_2_en,
    output led_3_en,
    output led_4_en
);

    assign led_1_en = 1'b1;
    assign led_2_en = 1'b1;
    assign led_3_en = 1'b1;
    assign led_4_en = 1'b1;

    assign led_1 = ~sw_1;
    assign led_2 = ~sw_2;
    assign led_3 = ~sw_3;
    assign led_4 = ~sw_4;

endmodule
