-module(rsa_keys).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch]).

-export([decode_pem_to_der/1, generate_rsa_keys/0, sign_message/2, sign_message_with_pem_string/2, verify_message/3, verify_message_with_pem_string/3, encrypt_message/2, decrypt_message/2]).
-export_type([private_key/0, public_key/0, signature_type/0, error_decrypt/0]).

-type private_key() :: {private_key, bitstring(), binary()}.

-type public_key() :: {public_key, bitstring(), binary()}.

-type signature_type() :: valid_signature | invalid_signature.

-type error_decrypt() :: integrity | format | other.

-file("/home/jmrflora/repos/rsa_keys/src/rsa_keys.gleam", 27).
-spec decode_pem_to_der(binary()) -> {ok, bitstring()} | {error, binary()}.
decode_pem_to_der(Key) ->
    rsa_keys_ffi:decode_pem_to_der(gleam_stdlib:identity(Key)).

-file("/home/jmrflora/repos/rsa_keys/src/rsa_keys.gleam", 39).
-spec generate_rsa_keys() -> {public_key(), private_key()}.
generate_rsa_keys() ->
    {Pubkeypem, Prvtkeypem, Pubkeyder, Prvtkeyder} = rsa_keys_ffi:generate_rsa_key_pair(
        
    ),
    Pubkey = {public_key, Pubkeyder, Pubkeypem},
    Prvtkey = {private_key, Prvtkeyder, Prvtkeypem},
    {Pubkey, Prvtkey}.

-file("/home/jmrflora/repos/rsa_keys/src/rsa_keys.gleam", 55).
-spec sign_message(bitstring(), private_key()) -> {ok, bitstring()} |
    {error, binary()}.
sign_message(Msg, Prvtkey) ->
    rsa_keys_ffi:sign_message(Msg, erlang:element(2, Prvtkey)).

-file("/home/jmrflora/repos/rsa_keys/src/rsa_keys.gleam", 60).
-spec sign_message_with_pem_string(bitstring(), binary()) -> {ok, bitstring()} |
    {error, binary()}.
sign_message_with_pem_string(Msg, Prvtkey_pem) ->
    gleam@result:'try'(
        decode_pem_to_der(Prvtkey_pem),
        fun(Private_key_der) ->
            rsa_keys_ffi:sign_message(Msg, Private_key_der)
        end
    ).

-file("/home/jmrflora/repos/rsa_keys/src/rsa_keys.gleam", 82).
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

-file("/home/jmrflora/repos/rsa_keys/src/rsa_keys.gleam", 95).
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

-file("/home/jmrflora/repos/rsa_keys/src/rsa_keys.gleam", 127).
-spec encrypt_message(bitstring(), public_key()) -> bitstring().
encrypt_message(Msg, Pubkey) ->
    _assert_subject = rsa_keys_ffi:encrypt_message(
        Msg,
        erlang:element(2, Pubkey)
    ),
    {ok, M} = case _assert_subject of
        {ok, _} -> _assert_subject;
        _assert_fail ->
            erlang:error(#{gleam_error => let_assert,
                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                        value => _assert_fail,
                        module => <<"rsa_keys"/utf8>>,
                        function => <<"encrypt_message"/utf8>>,
                        line => 131})
    end,
    M.

-file("/home/jmrflora/repos/rsa_keys/src/rsa_keys.gleam", 142).
-spec decrypt_message(bitstring(), private_key()) -> {ok, bitstring()} |
    {error, error_decrypt()}.
decrypt_message(Msg, Prvtkey) ->
    case rsa_keys_ffi:decrypt_message(Msg, erlang:element(2, Prvtkey)) of
        {error, E} ->
            {error, E};

        {ok, M} ->
            {ok, M}
    end.
