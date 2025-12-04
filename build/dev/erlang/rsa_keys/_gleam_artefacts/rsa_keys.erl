-module(rsa_keys).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/rsa_keys.gleam").
-export([decode_pem_to_der/1, generate_rsa_keys/0, sign_message/2, sign_message_with_pem_string/2, verify_message/3, verify_message_with_pem_string/3, encrypt_message/2, decrypt_message/2]).
-export_type([private_key/0, public_key/0, signature_type/0, error_decrypt/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

?MODULEDOC(
    " Simple and easy set of functions to generate rsa keys, sign a message and verify it, targeting erlang.\n"
    "\n"
    " Funções simples e fáceis para gerar chaves rsa, assinar uma mensagem e verificála, usando erlang.\n"
).

-type private_key() :: {private_key, bitstring(), binary()}.

-type public_key() :: {public_key, bitstring(), binary()}.

-type signature_type() :: valid_signature | invalid_signature.

-type error_decrypt() :: integrity | format | other.

-file("src/rsa_keys.gleam", 27).
?DOC(" Decode a pem key to a der binary\n").
-spec decode_pem_to_der(binary()) -> {ok, bitstring()} | {error, binary()}.
decode_pem_to_der(Key) ->
    rsa_keys_ffi:decode_pem_to_der(gleam_stdlib:identity(Key)).

-file("src/rsa_keys.gleam", 39).
?DOC(
    " Generate public and private RSA key pairs.\n"
    "\n"
    " The pem records are PEM encoded and thus human readable.\n"
).
-spec generate_rsa_keys() -> {public_key(), private_key()}.
generate_rsa_keys() ->
    {Pubkeypem, Prvtkeypem, Pubkeyder, Prvtkeyder} = rsa_keys_ffi:generate_rsa_key_pair(
        
    ),
    Pubkey = {public_key, Pubkeyder, Pubkeypem},
    Prvtkey = {private_key, Prvtkeyder, Prvtkeypem},
    {Pubkey, Prvtkey}.

-file("src/rsa_keys.gleam", 55).
?DOC(
    " Hash a message using sha256 and sign it using a private key.\n"
    "\n"
    " The returned signature can then be base16 encoded for readability.\n"
).
-spec sign_message(bitstring(), private_key()) -> {ok, bitstring()} |
    {error, binary()}.
sign_message(Msg, Prvtkey) ->
    rsa_keys_ffi:sign_message(Msg, erlang:element(2, Prvtkey)).

-file("src/rsa_keys.gleam", 60).
?DOC(" Same as sign_message but uses pem string as the argument.\n").
-spec sign_message_with_pem_string(bitstring(), binary()) -> {ok, bitstring()} |
    {error, binary()}.
sign_message_with_pem_string(Msg, Prvtkey_pem) ->
    gleam@result:'try'(
        decode_pem_to_der(Prvtkey_pem),
        fun(Private_key_der) ->
            rsa_keys_ffi:sign_message(Msg, Private_key_der)
        end
    ).

-file("src/rsa_keys.gleam", 82).
?DOC(
    " verify a message against its sha256 hash and signature using a public key.\n"
    "\n"
    " returns a Ok(True) for valid signature\n"
    "\n"
    " returns a Ok(False) for invalid signature\n"
    "\n"
    " returns an Error for runtime issues.\n"
).
-spec verify_message(bitstring(), public_key(), bitstring()) -> {ok, boolean()} |
    {error, binary()}.
verify_message(Msg, Public_key, Signature) ->
    case rsa_keys_ffi:verify_message(
        Msg,
        erlang:element(2, Public_key),
        Signature
    ) of
        {ok, valid_signature} ->
            {ok, true};

        {ok, invalid_signature} ->
            {ok, false};

        {error, Reason} ->
            {error, Reason}
    end.

-file("src/rsa_keys.gleam", 95).
?DOC(" Same as verify_message but with pem string as the argument.\n").
-spec verify_message_with_pem_string(bitstring(), binary(), bitstring()) -> {ok,
        boolean()} |
    {error, binary()}.
verify_message_with_pem_string(Msg, Public_key_pem, Signature) ->
    case decode_pem_to_der(Public_key_pem) of
        {ok, Public_key_der} ->
            case rsa_keys_ffi:verify_message(Msg, Public_key_der, Signature) of
                {ok, valid_signature} ->
                    {ok, true};

                {ok, invalid_signature} ->
                    {ok, false};

                {error, Reason} ->
                    {error, Reason}
            end;

        {error, Reason@1} ->
            {error, Reason@1}
    end.

-file("src/rsa_keys.gleam", 127).
?DOC(
    " encrypt a message and a hash attached to it's end for proper validation later.\n"
    " the message can then be base 16 encoded for readability/storage.\n"
).
-spec encrypt_message(bitstring(), public_key()) -> bitstring().
encrypt_message(Msg, Pubkey) ->
    M@1 = case rsa_keys_ffi:encrypt_message(Msg, erlang:element(2, Pubkey)) of
        {ok, M} -> M;
        _assert_fail ->
            erlang:error(#{gleam_error => let_assert,
                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                        file => <<?FILEPATH/utf8>>,
                        module => <<"rsa_keys"/utf8>>,
                        function => <<"encrypt_message"/utf8>>,
                        line => 131,
                        value => _assert_fail,
                        start => 3636,
                        'end' => 3690,
                        pattern_start => 3647,
                        pattern_end => 3652})
    end,
    M@1.

-file("src/rsa_keys.gleam", 142).
?DOC(" decrypt a message and it's hash, compare the two and return it if valid.\n").
-spec decrypt_message(bitstring(), private_key()) -> {ok, bitstring()} |
    {error, error_decrypt()}.
decrypt_message(Msg, Prvtkey) ->
    case rsa_keys_ffi:decrypt_message(Msg, erlang:element(2, Prvtkey)) of
        {error, E} ->
            {error, E};

        {ok, M} ->
            {ok, M}
    end.
