-module(ywt@internal@core).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/ywt/internal/core.gleam").
-export([bits_to_json/1, int_to_json/1, bits_decoder/0, int_decoder/0, curve_decoder/0, named_curve/1, named_curve_size/1, rsa_padding/1, digest_type/1, digest_size/1]).
-export_type([parse_error/0, named_curve/0, padding/0, digest_type/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

?MODULEDOC(false).

-type parse_error() :: malformed_token |
    invalid_header_encoding |
    invalid_payload_encoding |
    invalid_signature_encoding |
    {invalid_header_json, gleam@json:decode_error()} |
    {invalid_payload_json, gleam@json:decode_error()} |
    no_matching_key |
    invalid_signature |
    {token_expired, gleam@time@timestamp:timestamp()} |
    {token_not_yet_valid, gleam@time@timestamp:timestamp()} |
    {invalid_issuer, list(binary()), binary()} |
    {invalid_audience, list(binary()), binary()} |
    {invalid_subject, list(binary()), binary()} |
    {invalid_id, list(binary()), binary()} |
    {missing_claim, binary()} |
    {claim_decoding_error, binary(), list(gleam@dynamic@decode:decode_error())} |
    {invalid_custom_claim, binary()} |
    {payload_decoding_error, list(gleam@dynamic@decode:decode_error())}.

-type named_curve() :: secp256r1 | secp384r1 | secp521r1.

-type padding() :: rsa_pkcs1_padding | rsa_pkcs1_pss_padding.

-type digest_type() :: sha256 | sha384 | sha512.

-file("src/ywt/internal/core.gleam", 39).
?DOC(false).
-spec bits_to_json(bitstring()) -> gleam@json:json().
bits_to_json(Bits) ->
    gleam@json:string(gleam@bit_array:base64_url_encode(Bits, false)).

-file("src/ywt/internal/core.gleam", 49).
?DOC(false).
-spec int_byte_size(bigi:big_int(), integer()) -> integer().
int_byte_size(Int, Bytes) ->
    case bigi_ffi:compare(Int, bigi_ffi:zero()) of
        gt ->
            int_byte_size(bigi_ffi:bitwise_shift_right(Int, 8), Bytes + 1);

        _ ->
            Bytes
    end.

-file("src/ywt/internal/core.gleam", 43).
?DOC(false).
-spec int_to_json(bigi:big_int()) -> gleam@json:json().
int_to_json(Int) ->
    Size = int_byte_size(Int, 0),
    Bytes@1 = case bigi_ffi:to_bytes(Int, big_endian, unsigned, Size) of
        {ok, Bytes} -> Bytes;
        _assert_fail ->
            erlang:error(#{gleam_error => let_assert,
                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                        file => <<?FILEPATH/utf8>>,
                        module => <<"ywt/internal/core"/utf8>>,
                        function => <<"int_to_json"/utf8>>,
                        line => 45,
                        value => _assert_fail,
                        start => 1430,
                        'end' => 1508,
                        pattern_start => 1441,
                        pattern_end => 1450})
    end,
    gleam@json:string(gleam@bit_array:base64_url_encode(Bytes@1, false)).

-file("src/ywt/internal/core.gleam", 56).
?DOC(false).
-spec bits_decoder() -> gleam@dynamic@decode:decoder(bitstring()).
bits_decoder() ->
    gleam@dynamic@decode:then(
        {decoder, fun gleam@dynamic@decode:decode_string/1},
        fun(Str) -> case gleam@bit_array:base64_url_decode(Str) of
                {ok, Bits} ->
                    gleam@dynamic@decode:success(Bits);

                {error, _} ->
                    gleam@dynamic@decode:failure(<<>>, <<"Base64Url"/utf8>>)
            end end
    ).

-file("src/ywt/internal/core.gleam", 31).
?DOC(false).
-spec int_decoder() -> gleam@dynamic@decode:decoder(bigi:big_int()).
int_decoder() ->
    gleam@dynamic@decode:then(
        bits_decoder(),
        fun(Bits) -> case bigi_ffi:from_bytes(Bits, big_endian, unsigned) of
                {ok, Int} ->
                    gleam@dynamic@decode:success(Int);

                {error, _} ->
                    gleam@dynamic@decode:failure(
                        bigi_ffi:zero(),
                        <<"BigInt"/utf8>>
                    )
            end end
    ).

-file("src/ywt/internal/core.gleam", 73).
?DOC(false).
-spec curve_decoder() -> gleam@dynamic@decode:decoder(named_curve()).
curve_decoder() ->
    gleam@dynamic@decode:then(
        {decoder, fun gleam@dynamic@decode:decode_string/1},
        fun(Crv) -> case Crv of
                <<"P-256"/utf8>> ->
                    gleam@dynamic@decode:success(secp256r1);

                <<"P-384"/utf8>> ->
                    gleam@dynamic@decode:success(secp384r1);

                <<"P-521"/utf8>> ->
                    gleam@dynamic@decode:success(secp521r1);

                _ ->
                    gleam@dynamic@decode:failure(secp256r1, <<"crv"/utf8>>)
            end end
    ).

-file("src/ywt/internal/core.gleam", 90).
?DOC(false).
-spec named_curve(named_curve()) -> binary().
named_curve(Curve) ->
    case Curve of
        secp256r1 ->
            <<"P-256"/utf8>>;

        secp384r1 ->
            <<"P-384"/utf8>>;

        secp521r1 ->
            <<"P-521"/utf8>>
    end.

-file("src/ywt/internal/core.gleam", 98).
?DOC(false).
-spec named_curve_size(named_curve()) -> integer().
named_curve_size(Curve) ->
    case Curve of
        secp256r1 ->
            32;

        secp384r1 ->
            48;

        secp521r1 ->
            66
    end.

-file("src/ywt/internal/core.gleam", 112).
?DOC(false).
-spec rsa_padding(padding()) -> binary().
rsa_padding(Padding) ->
    case Padding of
        rsa_pkcs1_padding ->
            <<"RSASSA-PKCS1-v1_5"/utf8>>;

        rsa_pkcs1_pss_padding ->
            <<"RSA-PSS"/utf8>>
    end.

-file("src/ywt/internal/core.gleam", 126).
?DOC(false).
-spec digest_type(digest_type()) -> binary().
digest_type(Digest_type) ->
    case Digest_type of
        sha256 ->
            <<"SHA-256"/utf8>>;

        sha384 ->
            <<"SHA-384"/utf8>>;

        sha512 ->
            <<"SHA-512"/utf8>>
    end.

-file("src/ywt/internal/core.gleam", 134).
?DOC(false).
-spec digest_size(digest_type()) -> integer().
digest_size(Digest_type) ->
    case Digest_type of
        sha256 ->
            32;

        sha384 ->
            48;

        sha512 ->
            64
    end.
