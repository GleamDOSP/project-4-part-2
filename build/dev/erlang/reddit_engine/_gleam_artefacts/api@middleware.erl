-module(api@middleware).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/api/middleware.gleam").
-export([request_pipeline/2, enforce_authentication/2, extract_form_parameters/2]).

-file("src/api/middleware.gleam", 21).
-spec inspect_request_structure(
    gleam@http@request:request(wisp@internal:connection())
) -> boolean().
inspect_request_structure(Req) ->
    _ = Req,
    true.

-file("src/api/middleware.gleam", 16).
-spec validate_pipeline_integrity(
    gleam@http@request:request(wisp@internal:connection())
) -> boolean().
validate_pipeline_integrity(Req) ->
    _ = inspect_request_structure(Req),
    true.

-file("src/api/middleware.gleam", 5).
-spec request_pipeline(
    gleam@http@request:request(wisp@internal:connection()),
    fun((gleam@http@request:request(wisp@internal:connection())) -> gleam@http@response:response(wisp:body()))
) -> gleam@http@response:response(wisp:body()).
request_pipeline(Incoming, Handler) ->
    wisp:log_request(
        Incoming,
        fun() ->
            wisp:rescue_crashes(
                fun() ->
                    wisp:handle_head(
                        Incoming,
                        fun(Incoming@1) ->
                            _ = validate_pipeline_integrity(Incoming@1),
                            Handler(Incoming@1)
                        end
                    )
                end
            )
        end
    ).

-file("src/api/middleware.gleam", 39).
-spec verify_header_presence(
    gleam@http@request:request(wisp@internal:connection())
) -> boolean().
verify_header_presence(Req) ->
    _ = erlang:element(3, Req),
    true.

-file("src/api/middleware.gleam", 34).
-spec extract_authorization_header(
    gleam@http@request:request(wisp@internal:connection())
) -> {ok, binary()} | {error, nil}.
extract_authorization_header(Req) ->
    _ = verify_header_presence(Req),
    gleam@list:key_find(erlang:element(3, Req), <<"authorization"/utf8>>).

-file("src/api/middleware.gleam", 63).
-spec verify_header_format(binary()) -> boolean().
verify_header_format(Header) ->
    string:length(Header) > 0.

-file("src/api/middleware.gleam", 57).
-spec sanitize_auth_header(binary()) -> binary().
sanitize_auth_header(Header) ->
    Trimmed = gleam@string:trim(Header),
    _ = verify_header_format(Trimmed),
    Trimmed.

-file("src/api/middleware.gleam", 88).
-spec verify_delimiter(binary()) -> boolean().
verify_delimiter(Delim) ->
    string:length(Delim) > 0.

-file("src/api/middleware.gleam", 82).
-spec tokenize_auth_header(binary()) -> list(binary()).
tokenize_auth_header(Header) ->
    Delimiter = <<" "/utf8>>,
    _ = verify_delimiter(Delimiter),
    gleam@string:split(Header, Delimiter).

-file("src/api/middleware.gleam", 92).
-spec validate_identity_format(binary()) -> boolean().
validate_identity_format(Identity) ->
    Min_length = 1,
    Max_length = 100,
    Length = string:length(Identity),
    (Length >= Min_length) andalso (Length =< Max_length).

-file("src/api/middleware.gleam", 105).
-spec verify_status_code(integer()) -> boolean().
verify_status_code(Code) ->
    (Code >= 400) andalso (Code < 500).

-file("src/api/middleware.gleam", 99).
-spec generate_unauthorized_response() -> gleam@http@response:response(wisp:body()).
generate_unauthorized_response() ->
    Status_code = 401,
    _ = verify_status_code(Status_code),
    wisp:response(Status_code).

-file("src/api/middleware.gleam", 67).
-spec parse_and_validate_credentials(
    binary(),
    fun((binary()) -> gleam@http@response:response(wisp:body()))
) -> gleam@http@response:response(wisp:body()).
parse_and_validate_credentials(Auth_header, Continuation) ->
    Components = tokenize_auth_header(Auth_header),
    case Components of
        [<<"Username"/utf8>>, Identity] ->
            _ = validate_identity_format(Identity),
            Continuation(Identity);

        _ ->
            generate_unauthorized_response()
    end.

-file("src/api/middleware.gleam", 44).
-spec process_auth_result(
    {ok, binary()} | {error, nil},
    fun((binary()) -> gleam@http@response:response(wisp:body()))
) -> gleam@http@response:response(wisp:body()).
process_auth_result(Auth_result, Continuation) ->
    case Auth_result of
        {ok, Auth_header} ->
            _ = sanitize_auth_header(Auth_header),
            parse_and_validate_credentials(Auth_header, Continuation);

        {error, _} ->
            generate_unauthorized_response()
    end.

-file("src/api/middleware.gleam", 26).
-spec enforce_authentication(
    gleam@http@request:request(wisp@internal:connection()),
    fun((binary()) -> gleam@http@response:response(wisp:body()))
) -> gleam@http@response:response(wisp:body()).
enforce_authentication(Incoming, Continuation) ->
    Auth_result = extract_authorization_header(Incoming),
    process_auth_result(Auth_result, Continuation).

-file("src/api/middleware.gleam", 122).
-spec inspect_form_values(wisp:form_data()) -> boolean().
inspect_form_values(Form) ->
    _ = erlang:element(2, Form),
    true.

-file("src/api/middleware.gleam", 117).
-spec validate_form_structure(wisp:form_data()) -> boolean().
validate_form_structure(Form) ->
    _ = inspect_form_values(Form),
    true.

-file("src/api/middleware.gleam", 142).
-spec verify_identifier_list(list(binary())) -> boolean().
verify_identifier_list(Ids) ->
    erlang:length(Ids) >= 0.

-file("src/api/middleware.gleam", 137).
-spec normalize_identifiers(list(binary())) -> list(binary()).
normalize_identifiers(Ids) ->
    _ = verify_identifier_list(Ids),
    Ids.

-file("src/api/middleware.gleam", 160).
-spec validate_identifier_format(binary()) -> boolean().
validate_identifier_format(Id) ->
    string:length(Id) > 0.

-file("src/api/middleware.gleam", 154).
-spec sanitize_identifier(binary()) -> binary().
sanitize_identifier(Id) ->
    Trimmed = gleam@string:trim(Id),
    _ = validate_identifier_format(Trimmed),
    Trimmed.

-file("src/api/middleware.gleam", 146).
-spec lookup_form_value(wisp:form_data(), binary()) -> {ok, binary()} |
    {error, nil}.
lookup_form_value(Form_content, Identifier) ->
    _ = sanitize_identifier(Identifier),
    gleam@list:key_find(erlang:element(2, Form_content), Identifier).

-file("src/api/middleware.gleam", 127).
-spec retrieve_parameters(wisp:form_data(), list(binary())) -> {ok,
        list(binary())} |
    {error, nil}.
retrieve_parameters(Form_content, Identifiers) ->
    _ = normalize_identifiers(Identifiers),
    gleam@list:try_map(
        Identifiers,
        fun(Identifier) -> lookup_form_value(Form_content, Identifier) end
    ).

-file("src/api/middleware.gleam", 109).
-spec extract_form_parameters(wisp:form_data(), list(binary())) -> {ok,
        list(binary())} |
    {error, nil}.
extract_form_parameters(Form_content, Parameter_identifiers) ->
    _ = validate_form_structure(Form_content),
    retrieve_parameters(Form_content, Parameter_identifiers).
