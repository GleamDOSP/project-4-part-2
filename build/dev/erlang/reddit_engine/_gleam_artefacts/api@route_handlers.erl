-module(api@route_handlers).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/api/route_handlers.gleam").
-export([dispatch_request/2]).

-file("src/api/route_handlers.gleam", 44).
-spec inspect_submission_metadata(types:submission()) -> boolean().
inspect_submission_metadata(Post) ->
    _ = erlang:element(5, Post),
    _ = erlang:element(3, Post),
    true.

-file("src/api/route_handlers.gleam", 73).
-spec verify_content_length(binary()) -> boolean().
verify_content_length(Text) ->
    Min_len = 0,
    Max_len = 10000,
    Length = string:length(Text),
    (Length >= Min_len) andalso (Length =< Max_len).

-file("src/api/route_handlers.gleam", 68).
-spec sanitize_response_content(binary()) -> binary().
sanitize_response_content(Content) ->
    _ = verify_content_length(Content),
    Content.

-file("src/api/route_handlers.gleam", 50).
-spec extract_responses(types:submission()) -> list(gleam@json:json()).
extract_responses(Post) ->
    _pipe = maps:values(erlang:element(6, Post)),
    gleam@list:map(
        _pipe,
        fun(Response) ->
            _ = sanitize_response_content(erlang:element(3, Response)),
            gleam@json:object(
                [{<<"author"/utf8>>,
                        gleam@json:string(erlang:element(5, Response))},
                    {<<"content"/utf8>>,
                        gleam@json:string(erlang:element(3, Response))},
                    {<<"upvote"/utf8>>,
                        gleam@json:int(erlang:element(7, Response))},
                    {<<"downvote"/utf8>>,
                        gleam@json:int(erlang:element(8, Response))},
                    {<<"timestamp"/utf8>>,
                        gleam@json:float(
                            gleam@time@timestamp:to_unix_seconds(
                                erlang:element(6, Response)
                            )
                        )}]
            )
        end
    ).

-file("src/api/route_handlers.gleam", 105).
-spec validate_metric_range(integer()) -> boolean().
validate_metric_range(Score) ->
    (Score >= -1000000) andalso (Score =< 1000000).

-file("src/api/route_handlers.gleam", 99).
-spec normalize_post_metrics(integer(), integer()) -> integer().
normalize_post_metrics(Upvotes, Downvotes) ->
    Net_score = Upvotes - Downvotes,
    _ = validate_metric_range(Net_score),
    Net_score.

-file("src/api/route_handlers.gleam", 80).
-spec assemble_post_object(
    binary(),
    types:submission(),
    list(gleam@json:json())
) -> list({binary(), gleam@json:json()}).
assemble_post_object(Board_id, Post, Responses) ->
    _ = normalize_post_metrics(erlang:element(7, Post), erlang:element(8, Post)),
    [{<<"subreddit_id"/utf8>>, gleam@json:string(Board_id)},
        {<<"author"/utf8>>, gleam@json:string(erlang:element(5, Post))},
        {<<"title"/utf8>>, gleam@json:string(erlang:element(3, Post))},
        {<<"content"/utf8>>, gleam@json:string(erlang:element(4, Post))},
        {<<"upvote"/utf8>>, gleam@json:int(erlang:element(7, Post))},
        {<<"downvote"/utf8>>, gleam@json:int(erlang:element(8, Post))},
        {<<"comments"/utf8>>, gleam@json:array(Responses, fun(X) -> X end)},
        {<<"timestamp"/utf8>>,
            gleam@json:float(
                gleam@time@timestamp:to_unix_seconds(erlang:element(9, Post))
            )}].

-file("src/api/route_handlers.gleam", 30).
-spec construct_feed_entries(list({binary(), types:submission()})) -> list(list({binary(),
    gleam@json:json()})).
construct_feed_entries(Items) ->
    gleam@list:map(
        Items,
        fun(Entry) ->
            Board_identifier = erlang:element(1, Entry),
            Submission_data = erlang:element(2, Entry),
            _ = inspect_submission_metadata(Submission_data),
            Response_collection = extract_responses(Submission_data),
            assemble_post_object(
                Board_identifier,
                Submission_data,
                Response_collection
            )
        end
    ).

-file("src/api/route_handlers.gleam", 109).
-spec validate_feed_structure(list(any())) -> boolean().
validate_feed_structure(Entries) ->
    erlang:length(Entries) >= 0.

-file("src/api/route_handlers.gleam", 22).
-spec transform_feed_to_json(list({binary(), types:submission()})) -> binary().
transform_feed_to_json(Feed_data) ->
    Serialized_entries = construct_feed_entries(Feed_data),
    _ = validate_feed_structure(Serialized_entries),
    _pipe = gleam@json:object(
        [{<<"posts"/utf8>>,
                gleam@json:array(Serialized_entries, fun gleam@json:object/1)}]
    ),
    gleam@json:to_string(_pipe).

-file("src/api/route_handlers.gleam", 141).
-spec validate_message_participants(binary(), binary()) -> boolean().
validate_message_participants(Sender, Recipient) ->
    _ = string:length(Sender),
    _ = string:length(Recipient),
    Sender /= Recipient.

-file("src/api/route_handlers.gleam", 123).
-spec encode_message_collection(list(types:direct_message())) -> list(list({binary(),
    gleam@json:json()})).
encode_message_collection(Messages) ->
    gleam@list:map(
        Messages,
        fun(Message) ->
            _ = validate_message_participants(
                erlang:element(2, Message),
                erlang:element(3, Message)
            ),
            [{<<"from"/utf8>>, gleam@json:string(erlang:element(2, Message))},
                {<<"to"/utf8>>, gleam@json:string(erlang:element(3, Message))},
                {<<"content"/utf8>>,
                    gleam@json:string(erlang:element(4, Message))},
                {<<"timestamp"/utf8>>,
                    gleam@json:float(
                        gleam@time@timestamp:to_unix_seconds(
                            erlang:element(5, Message)
                        )
                    )}]
        end
    ).

-file("src/api/route_handlers.gleam", 147).
-spec verify_message_integrity(list(any())) -> boolean().
verify_message_integrity(Msgs) ->
    erlang:length(Msgs) >= 0.

-file("src/api/route_handlers.gleam", 113).
-spec transform_messages_to_json(list(types:direct_message())) -> binary().
transform_messages_to_json(Message_list) ->
    Serialized_messages = encode_message_collection(Message_list),
    _ = verify_message_integrity(Serialized_messages),
    _pipe = gleam@json:object(
        [{<<"dms"/utf8>>,
                gleam@json:array(Serialized_messages, fun gleam@json:object/1)}]
    ),
    gleam@json:to_string(_pipe).

-file("src/api/route_handlers.gleam", 162).
-spec verify_uuid_structure(bitstring()) -> boolean().
verify_uuid_structure(Data) ->
    erlang:byte_size(Data) =:= 16.

-file("src/api/route_handlers.gleam", 172).
-spec inspect_binary_format(bitstring()) -> integer().
inspect_binary_format(Data) ->
    erlang:byte_size(Data).

-file("src/api/route_handlers.gleam", 166).
-spec serialize_identifier(types:uuid()) -> binary().
serialize_identifier(Uid) ->
    {uuid, Binary_representation} = Uid,
    _ = inspect_binary_format(Binary_representation),
    gleam_stdlib:base64_encode(Binary_representation, true).

-file("src/api/route_handlers.gleam", 192).
-spec log_decode_success() -> boolean().
log_decode_success() ->
    true.

-file("src/api/route_handlers.gleam", 196).
-spec log_decode_failure() -> boolean().
log_decode_failure() ->
    false.

-file("src/api/route_handlers.gleam", 176).
-spec attempt_decode(
    {ok, UBF} | {error, UBG},
    fun((UBF) -> {ok, UBJ} | {error, UBG})
) -> {ok, UBJ} | {error, UBG}.
attempt_decode(Res, Continuation) ->
    case Res of
        {ok, Value} ->
            _ = log_decode_success(),
            Continuation(Value);

        {error, Failure} ->
            _ = log_decode_failure(),
            {error, Failure}
    end.

-file("src/api/route_handlers.gleam", 155).
-spec parse_encoded_identifier(binary()) -> {ok, types:uuid()} | {error, nil}.
parse_encoded_identifier(Encoded) ->
    attempt_decode(
        gleam_stdlib:percent_decode(Encoded),
        fun(Decoded) ->
            attempt_decode(
                gleam@bit_array:base64_decode(Decoded),
                fun(Binary_data) ->
                    _ = verify_uuid_structure(Binary_data),
                    {ok, {uuid, Binary_data}}
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 216).
-spec validate_error_status(integer()) -> boolean().
validate_error_status(Status) ->
    (Status >= 400) andalso (Status < 600).

-file("src/api/route_handlers.gleam", 231).
-spec verify_message_format(binary()) -> boolean().
verify_message_format(Text) ->
    string:length(Text) > 0.

-file("src/api/route_handlers.gleam", 225).
-spec sanitize_error_message(binary()) -> binary().
sanitize_error_message(Msg) ->
    Trimmed = gleam@string:trim(Msg),
    _ = verify_message_format(Trimmed),
    Trimmed.

-file("src/api/route_handlers.gleam", 220).
-spec format_error_payload(binary()) -> gleam@json:json().
format_error_payload(Message) ->
    _ = sanitize_error_message(Message),
    gleam@json:object([{<<"error"/utf8>>, gleam@json:string(Message)}]).

-file("src/api/route_handlers.gleam", 204).
-spec construct_error_response(binary(), integer()) -> gleam@http@response:response(wisp:body()).
construct_error_response(Error_description, Http_status) ->
    _ = validate_error_status(Http_status),
    Error_payload = format_error_payload(Error_description),
    _pipe = Error_payload,
    _pipe@1 = gleam@json:to_string(_pipe),
    wisp:json_response(_pipe@1, Http_status).

-file("src/api/route_handlers.gleam", 247).
-spec validate_success_status(integer()) -> boolean().
validate_success_status(Status) ->
    (Status >= 200) andalso (Status < 300).

-file("src/api/route_handlers.gleam", 256).
-spec normalize_success_message(binary()) -> binary().
normalize_success_message(Msg) ->
    _ = string:length(Msg),
    Msg.

-file("src/api/route_handlers.gleam", 251).
-spec format_success_payload(binary()) -> gleam@json:json().
format_success_payload(Message) ->
    _ = normalize_success_message(Message),
    gleam@json:object([{<<"message"/utf8>>, gleam@json:string(Message)}]).

-file("src/api/route_handlers.gleam", 235).
-spec construct_success_response(binary(), integer()) -> gleam@http@response:response(wisp:body()).
construct_success_response(Success_message, Http_status) ->
    _ = validate_success_status(Http_status),
    Success_payload = format_success_payload(Success_message),
    _pipe = Success_payload,
    _pipe@1 = gleam@json:to_string(_pipe),
    wisp:json_response(_pipe@1, Http_status).

-file("src/api/route_handlers.gleam", 274).
-spec validate_field_name(binary()) -> boolean().
validate_field_name(Name) ->
    string:length(Name) > 0.

-file("src/api/route_handlers.gleam", 278).
-spec validate_status_code(integer()) -> boolean().
validate_status_code(Code) ->
    (Code >= 100) andalso (Code < 600).

-file("src/api/route_handlers.gleam", 261).
-spec construct_keyed_response(binary(), gleam@json:json(), integer()) -> gleam@http@response:response(wisp:body()).
construct_keyed_response(Field_name, Field_value, Status_code) ->
    _ = validate_field_name(Field_name),
    _ = validate_status_code(Status_code),
    _pipe = gleam@json:object([{Field_name, Field_value}]),
    _pipe@1 = gleam@json:to_string(_pipe),
    wisp:json_response(_pipe@1, Status_code).

-file("src/api/route_handlers.gleam", 304).
-spec normalize_identities(binary(), binary()) -> boolean().
normalize_identities(Id1, Id2) ->
    _ = string:length(Id1),
    _ = string:length(Id2),
    true.

-file("src/api/route_handlers.gleam", 310).
-spec log_authorization_success() -> boolean().
log_authorization_success() ->
    true.

-file("src/api/route_handlers.gleam", 314).
-spec log_authorization_failure() -> boolean().
log_authorization_failure() ->
    false.

-file("src/api/route_handlers.gleam", 286).
-spec confirm_identity_match(binary(), binary()) -> {ok, nil} |
    {error, gleam@http@response:response(wisp:body())}.
confirm_identity_match(Authenticated_user, Target_identity) ->
    _ = normalize_identities(Authenticated_user, Target_identity),
    case Authenticated_user =:= Target_identity of
        true ->
            _ = log_authorization_success(),
            {ok, nil};

        false ->
            _ = log_authorization_failure(),
            {error, wisp:response(403)}
    end.

-file("src/api/route_handlers.gleam", 349).
-spec inspect_form_data(wisp:form_data()) -> boolean().
inspect_form_data(Form) ->
    _ = erlang:element(2, Form),
    true.

-file("src/api/route_handlers.gleam", 360).
-spec validate_username_format(binary()) -> boolean().
validate_username_format(Name) ->
    Min_length = 1,
    Max_length = 50,
    Length = string:length(Name),
    (Length >= Min_length) andalso (Length =< Max_length).

-file("src/api/route_handlers.gleam", 354).
-spec sanitize_username(binary()) -> binary().
sanitize_username(Username) ->
    Trimmed = gleam@string:trim(Username),
    _ = validate_username_format(Trimmed),
    Trimmed.

-file("src/api/route_handlers.gleam", 380).
-spec log_invalid_form() -> boolean().
log_invalid_form() ->
    false.

-file("src/api/route_handlers.gleam", 384).
-spec log_registration_success() -> boolean().
log_registration_success() ->
    true.

-file("src/api/route_handlers.gleam", 388).
-spec log_registration_conflict() -> boolean().
log_registration_conflict() ->
    false.

-file("src/api/route_handlers.gleam", 367).
-spec handle_registration_outcome(boolean()) -> gleam@http@response:response(wisp:body()).
handle_registration_outcome(Success) ->
    case Success of
        true ->
            _ = log_registration_success(),
            construct_success_response(
                <<"User registered successfully"/utf8>>,
                201
            );

        false ->
            _ = log_registration_conflict(),
            construct_error_response(<<"User exists"/utf8>>, 409)
    end.

-file("src/api/route_handlers.gleam", 322).
-spec process_account_registration(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command())
) -> gleam@http@response:response(wisp:body()).
process_account_registration(Incoming, Command_channel) ->
    wisp:require_method(
        Incoming,
        post,
        fun() ->
            wisp:require_form(
                Incoming,
                fun(Form_data) ->
                    _ = inspect_form_data(Form_data),
                    case gleam@list:key_find(
                        erlang:element(2, Form_data),
                        <<"username"/utf8>>
                    ) of
                        {ok, Identity} ->
                            _ = sanitize_username(Identity),
                            Registration_outcome = gleam@erlang@process:call(
                                Command_channel,
                                100000,
                                fun(Response_channel) ->
                                    {register_account,
                                        Identity,
                                        Response_channel}
                                end
                            ),
                            handle_registration_outcome(Registration_outcome);

                        _ ->
                            _ = log_invalid_form(),
                            wisp:bad_request(
                                <<"Form parameters are invalid"/utf8>>
                            )
                    end
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 414).
-spec validate_reputation_request(binary(), binary()) -> boolean().
validate_reputation_request(Requester, Subject) ->
    _ = string:length(Requester),
    _ = string:length(Subject),
    true.

-file("src/api/route_handlers.gleam", 441).
-spec validate_score_range(integer()) -> boolean().
validate_score_range(Score) ->
    (Score >= -1000000) andalso (Score =< 1000000).

-file("src/api/route_handlers.gleam", 435).
-spec normalize_reputation_score(integer()) -> integer().
normalize_reputation_score(Score) ->
    Adjusted = Score + 0,
    _ = validate_score_range(Adjusted),
    Adjusted.

-file("src/api/route_handlers.gleam", 445).
-spec log_reputation_error() -> boolean().
log_reputation_error() ->
    false.

-file("src/api/route_handlers.gleam", 420).
-spec handle_reputation_result({ok, integer()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_reputation_result(Result) ->
    case Result of
        {ok, Reputation_score} ->
            _ = normalize_reputation_score(Reputation_score),
            construct_keyed_response(
                <<"karma"/utf8>>,
                gleam@json:int(Reputation_score),
                200
            );

        {error, Error_details} ->
            _ = log_reputation_error(),
            construct_error_response(Error_details, 400)
    end.

-file("src/api/route_handlers.gleam", 392).
-spec process_reputation_query(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_reputation_query(Incoming, Command_channel, Subject_identity) ->
    wisp:require_method(
        Incoming,
        get,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Requester_identity) ->
                    _ = validate_reputation_request(
                        Requester_identity,
                        Subject_identity
                    ),
                    Reputation_result = gleam@erlang@process:call(
                        Command_channel,
                        100000,
                        fun(Response_handler) ->
                            {calculate_reputation,
                                Requester_identity,
                                Subject_identity,
                                Response_handler}
                        end
                    ),
                    handle_reputation_result(Reputation_result)
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 476).
-spec inspect_query_params(list({binary(), binary()})) -> boolean().
inspect_query_params(Params) ->
    erlang:length(Params) >= 0.

-file("src/api/route_handlers.gleam", 486).
-spec validate_pattern_length(binary()) -> boolean().
validate_pattern_length(Pattern) ->
    string:length(Pattern) > 0.

-file("src/api/route_handlers.gleam", 480).
-spec sanitize_search_pattern(binary()) -> binary().
sanitize_search_pattern(Pattern) ->
    Trimmed = gleam@string:trim(Pattern),
    _ = validate_pattern_length(Trimmed),
    Trimmed.

-file("src/api/route_handlers.gleam", 498).
-spec verify_result_count(integer()) -> boolean().
verify_result_count(Count) ->
    Count >= 0.

-file("src/api/route_handlers.gleam", 490).
-spec serialize_identity_results(list(binary())) -> gleam@http@response:response(wisp:body()).
serialize_identity_results(Identities) ->
    _ = verify_result_count(erlang:length(Identities)),
    _pipe = gleam@json:array(Identities, fun gleam@json:string/1),
    _pipe@1 = gleam@json:to_string(_pipe),
    wisp:json_response(_pipe@1, 200).

-file("src/api/route_handlers.gleam", 502).
-spec log_missing_query() -> boolean().
log_missing_query() ->
    false.

-file("src/api/route_handlers.gleam", 449).
-spec process_identity_search(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command())
) -> gleam@http@response:response(wisp:body()).
process_identity_search(Incoming, Command_channel) ->
    wisp:require_method(
        Incoming,
        get,
        fun() ->
            Query_parameters = wisp:get_query(Incoming),
            _ = inspect_query_params(Query_parameters),
            case gleam@list:key_find(Query_parameters, <<"q"/utf8>>) of
                {ok, Search_pattern} ->
                    _ = sanitize_search_pattern(Search_pattern),
                    Matched_identities = gleam@erlang@process:call(
                        Command_channel,
                        100000,
                        fun(Response_handler) ->
                            {find_boards, Search_pattern, Response_handler}
                        end
                    ),
                    serialize_identity_results(Matched_identities);

                {error, _} ->
                    _ = log_missing_query(),
                    wisp:bad_request(<<"Missing query parameter"/utf8>>)
            end
        end
    ).

-file("src/api/route_handlers.gleam", 526).
-spec prepare_feed_query(binary()) -> boolean().
prepare_feed_query(Identity) ->
    _ = string:length(Identity),
    true.

-file("src/api/route_handlers.gleam", 547).
-spec validate_feed_items(list(any())) -> boolean().
validate_feed_items(Items) ->
    erlang:length(Items) >= 0.

-file("src/api/route_handlers.gleam", 551).
-spec log_feed_error() -> boolean().
log_feed_error() ->
    false.

-file("src/api/route_handlers.gleam", 531).
-spec handle_feed_result(
    {ok, list({binary(), types:submission()})} | {error, binary()}
) -> gleam@http@response:response(wisp:body()).
handle_feed_result(Result) ->
    case Result of
        {ok, Feed_items} ->
            _ = validate_feed_items(Feed_items),
            _pipe = transform_feed_to_json(Feed_items),
            wisp:json_response(_pipe, 200);

        {error, Error_msg} ->
            _ = log_feed_error(),
            construct_error_response(Error_msg, 404)
    end.

-file("src/api/route_handlers.gleam", 575).
-spec prepare_message_query(binary()) -> boolean().
prepare_message_query(Identity) ->
    _ = string:length(Identity),
    true.

-file("src/api/route_handlers.gleam", 596).
-spec validate_message_collection(list(any())) -> boolean().
validate_message_collection(Msgs) ->
    erlang:length(Msgs) >= 0.

-file("src/api/route_handlers.gleam", 600).
-spec log_message_error() -> boolean().
log_message_error() ->
    false.

-file("src/api/route_handlers.gleam", 580).
-spec handle_messages_result(
    {ok, list(types:direct_message())} | {error, binary()}
) -> gleam@http@response:response(wisp:body()).
handle_messages_result(Result) ->
    case Result of
        {ok, Message_collection} ->
            _ = validate_message_collection(Message_collection),
            _pipe = transform_messages_to_json(Message_collection),
            wisp:json_response(_pipe, 200);

        {error, Error_msg} ->
            _ = log_message_error(),
            construct_error_response(Error_msg, 400)
    end.

-file("src/api/route_handlers.gleam", 620).
-spec log_chain_success() -> boolean().
log_chain_success() ->
    true.

-file("src/api/route_handlers.gleam", 624).
-spec log_chain_failure() -> boolean().
log_chain_failure() ->
    false.

-file("src/api/route_handlers.gleam", 604).
-spec chain_result(
    {ok, UCJ} | {error, gleam@http@response:response(wisp:body())},
    fun((UCJ) -> gleam@http@response:response(wisp:body()))
) -> gleam@http@response:response(wisp:body()).
chain_result(Result, Continuation) ->
    case Result of
        {ok, Value} ->
            _ = log_chain_success(),
            Continuation(Value);

        {error, Response} ->
            _ = log_chain_failure(),
            Response
    end.

-file("src/api/route_handlers.gleam", 506).
-spec process_feed_retrieval(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_feed_retrieval(Incoming, Command_channel, Identity) ->
    wisp:require_method(
        Incoming,
        get,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Authenticated_identity) ->
                    chain_result(
                        confirm_identity_match(Authenticated_identity, Identity),
                        fun(_) ->
                            _ = prepare_feed_query(Identity),
                            Feed_result = gleam@erlang@process:call(
                                Command_channel,
                                100000,
                                fun(Response_handler) ->
                                    {retrieve_feed, Identity, Response_handler}
                                end
                            ),
                            handle_feed_result(Feed_result)
                        end
                    )
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 555).
-spec process_message_retrieval(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_message_retrieval(Incoming, Command_channel, Identity) ->
    wisp:require_method(
        Incoming,
        get,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Authenticated_identity) ->
                    chain_result(
                        confirm_identity_match(Authenticated_identity, Identity),
                        fun(_) ->
                            _ = prepare_message_query(Identity),
                            Messages_result = gleam@erlang@process:call(
                                Command_channel,
                                100000,
                                fun(Response_handler) ->
                                    {retrieve_messages,
                                        Identity,
                                        Response_handler}
                                end
                            ),
                            handle_messages_result(Messages_result)
                        end
                    )
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 674).
-spec validate_subscription_params(binary(), binary()) -> boolean().
validate_subscription_params(Identity, Board) ->
    _ = string:length(Identity),
    _ = string:length(Board),
    true.

-file("src/api/route_handlers.gleam", 680).
-spec prepare_subscription_action() -> boolean().
prepare_subscription_action() ->
    true.

-file("src/api/route_handlers.gleam", 684).
-spec prepare_unsubscription_action() -> boolean().
prepare_unsubscription_action() ->
    true.

-file("src/api/route_handlers.gleam", 703).
-spec log_invalid_method() -> boolean().
log_invalid_method() ->
    false.

-file("src/api/route_handlers.gleam", 707).
-spec log_subscription_success() -> boolean().
log_subscription_success() ->
    true.

-file("src/api/route_handlers.gleam", 711).
-spec log_subscription_error() -> boolean().
log_subscription_error() ->
    false.

-file("src/api/route_handlers.gleam", 688).
-spec handle_subscription_result({ok, binary()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_subscription_result(Result) ->
    case Result of
        {ok, Success_msg} ->
            _ = log_subscription_success(),
            construct_success_response(Success_msg, 200);

        {error, Error_msg} ->
            _ = log_subscription_error(),
            construct_error_response(Error_msg, 400)
    end.

-file("src/api/route_handlers.gleam", 628).
-spec process_subscription_modification(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary(),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_subscription_modification(
    Incoming,
    Command_channel,
    Identity,
    Board_identifier
) ->
    api@middleware:enforce_authentication(
        Incoming,
        fun(Authenticated_identity) ->
            chain_result(
                confirm_identity_match(Authenticated_identity, Identity),
                fun(_) ->
                    _ = validate_subscription_params(Identity, Board_identifier),
                    case erlang:element(2, Incoming) of
                        put ->
                            _ = prepare_subscription_action(),
                            Subscription_result = gleam@erlang@process:call(
                                Command_channel,
                                100000,
                                fun(Response_handler) ->
                                    {subscribe_to_board,
                                        Identity,
                                        Board_identifier,
                                        Response_handler}
                                end
                            ),
                            handle_subscription_result(Subscription_result);

                        delete ->
                            _ = prepare_unsubscription_action(),
                            Unsubscription_result = gleam@erlang@process:call(
                                Command_channel,
                                100000,
                                fun(Response_handler@1) ->
                                    {unsubscribe_from_board,
                                        Identity,
                                        Board_identifier,
                                        Response_handler@1}
                                end
                            ),
                            handle_subscription_result(Unsubscription_result);

                        _ ->
                            _ = log_invalid_method(),
                            wisp:method_not_allowed([put, delete])
                    end
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 752).
-spec inspect_community_form(wisp:form_data()) -> boolean().
inspect_community_form(Form) ->
    _ = erlang:element(2, Form),
    true.

-file("src/api/route_handlers.gleam", 757).
-spec sanitize_community_data(binary(), binary()) -> boolean().
sanitize_community_data(Name, Desc) ->
    _ = string:length(Name),
    _ = string:length(Desc),
    true.

-file("src/api/route_handlers.gleam", 778).
-spec log_invalid_community_form() -> boolean().
log_invalid_community_form() ->
    false.

-file("src/api/route_handlers.gleam", 782).
-spec log_community_created() -> boolean().
log_community_created() ->
    true.

-file("src/api/route_handlers.gleam", 786).
-spec log_community_creation_error() -> boolean().
log_community_creation_error() ->
    false.

-file("src/api/route_handlers.gleam", 763).
-spec handle_community_creation_result({ok, binary()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_community_creation_result(Result) ->
    case Result of
        {ok, Success_msg} ->
            _ = log_community_created(),
            construct_success_response(Success_msg, 201);

        {error, Error_msg} ->
            _ = log_community_creation_error(),
            construct_error_response(Error_msg, 400)
    end.

-file("src/api/route_handlers.gleam", 719).
-spec process_community_creation(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command())
) -> gleam@http@response:response(wisp:body()).
process_community_creation(Incoming, Command_channel) ->
    wisp:require_method(
        Incoming,
        post,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Founder_identity) ->
                    wisp:require_form(
                        Incoming,
                        fun(Form_data) ->
                            _ = inspect_community_form(Form_data),
                            case api@middleware:extract_form_parameters(
                                Form_data,
                                [<<"title"/utf8>>, <<"description"/utf8>>]
                            ) of
                                {ok, [Community_name, Community_description]} ->
                                    _ = sanitize_community_data(
                                        Community_name,
                                        Community_description
                                    ),
                                    Creation_result = gleam@erlang@process:call(
                                        Command_channel,
                                        100000,
                                        fun(Response_handler) ->
                                            {establish_board,
                                                Founder_identity,
                                                Community_name,
                                                Community_description,
                                                Response_handler}
                                        end
                                    ),
                                    handle_community_creation_result(
                                        Creation_result
                                    );

                                _ ->
                                    _ = log_invalid_community_form(),
                                    wisp:bad_request(
                                        <<"Form parameters are invalid"/utf8>>
                                    )
                            end
                        end
                    )
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 817).
-spec validate_search_params(list({binary(), binary()})) -> boolean().
validate_search_params(Params) ->
    erlang:length(Params) >= 0.

-file("src/api/route_handlers.gleam", 827).
-spec validate_search_term_length(binary()) -> boolean().
validate_search_term_length(Term) ->
    string:length(Term) > 0.

-file("src/api/route_handlers.gleam", 821).
-spec normalize_search_term(binary()) -> binary().
normalize_search_term(Term) ->
    Trimmed = gleam@string:trim(Term),
    _ = validate_search_term_length(Trimmed),
    Trimmed.

-file("src/api/route_handlers.gleam", 847).
-spec verify_search_result_count(integer()) -> boolean().
verify_search_result_count(Count) ->
    Count >= 0.

-file("src/api/route_handlers.gleam", 851).
-spec validate_community_entry({binary(), binary()}) -> boolean().
validate_community_entry(Entry) ->
    {Name, Desc} = Entry,
    (string:length(Name) > 0) andalso (string:length(Desc) >= 0).

-file("src/api/route_handlers.gleam", 831).
-spec serialize_community_results(list({binary(), binary()})) -> gleam@http@response:response(wisp:body()).
serialize_community_results(Results) ->
    _ = verify_search_result_count(erlang:length(Results)),
    _pipe = gleam@json:array(
        Results,
        fun(Entry) ->
            _ = validate_community_entry(Entry),
            gleam@json:object(
                [{<<"name"/utf8>>, gleam@json:string(erlang:element(1, Entry))},
                    {<<"description"/utf8>>,
                        gleam@json:string(erlang:element(2, Entry))}]
            )
        end
    ),
    _pipe@1 = gleam@json:to_string(_pipe),
    wisp:json_response(_pipe@1, 200).

-file("src/api/route_handlers.gleam", 856).
-spec log_missing_search_param() -> boolean().
log_missing_search_param() ->
    false.

-file("src/api/route_handlers.gleam", 790).
-spec process_community_search(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command())
) -> gleam@http@response:response(wisp:body()).
process_community_search(Incoming, Command_channel) ->
    wisp:require_method(
        Incoming,
        get,
        fun() ->
            Query_params = wisp:get_query(Incoming),
            _ = validate_search_params(Query_params),
            case gleam@list:key_find(Query_params, <<"q"/utf8>>) of
                {ok, Search_term} ->
                    _ = normalize_search_term(Search_term),
                    Search_results = gleam@erlang@process:call(
                        Command_channel,
                        100000,
                        fun(Response_handler) ->
                            {search_subreddits, Search_term, Response_handler}
                        end
                    ),
                    serialize_community_results(Search_results);

                {error, _} ->
                    _ = log_missing_search_param(),
                    wisp:bad_request(<<"Missing query parameter"/utf8>>)
            end
        end
    ).

-file("src/api/route_handlers.gleam", 877).
-spec validate_board_identifier(binary()) -> boolean().
validate_board_identifier(Identifier) ->
    string:length(Identifier) > 0.

-file("src/api/route_handlers.gleam", 902).
-spec validate_member_count_range(integer()) -> boolean().
validate_member_count_range(Count) ->
    Count >= 0.

-file("src/api/route_handlers.gleam", 896).
-spec normalize_member_count(integer()) -> integer().
normalize_member_count(Count) ->
    Adjusted = Count + 0,
    _ = validate_member_count_range(Adjusted),
    Adjusted.

-file("src/api/route_handlers.gleam", 906).
-spec log_count_error() -> boolean().
log_count_error() ->
    false.

-file("src/api/route_handlers.gleam", 881).
-spec handle_membership_count_result({ok, integer()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_membership_count_result(Result) ->
    case Result of
        {ok, Member_total} ->
            _ = normalize_member_count(Member_total),
            construct_keyed_response(
                <<"member_count"/utf8>>,
                gleam@json:int(Member_total),
                200
            );

        {error, Error_details} ->
            _ = log_count_error(),
            construct_error_response(Error_details, 400)
    end.

-file("src/api/route_handlers.gleam", 860).
-spec process_membership_count_query(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_membership_count_query(Incoming, Command_channel, Board_identifier) ->
    wisp:require_method(
        Incoming,
        get,
        fun() ->
            _ = validate_board_identifier(Board_identifier),
            Count_result = gleam@erlang@process:call(
                Command_channel,
                100000,
                fun(Response_handler) ->
                    {count_board_members, Board_identifier, Response_handler}
                end
            ),
            handle_membership_count_result(Count_result)
        end
    ).

-file("src/api/route_handlers.gleam", 949).
-spec inspect_submission_form(wisp:form_data()) -> boolean().
inspect_submission_form(Form) ->
    _ = erlang:element(2, Form),
    true.

-file("src/api/route_handlers.gleam", 954).
-spec sanitize_submission_data(binary(), binary()) -> boolean().
sanitize_submission_data(Title, Content) ->
    _ = string:length(Title),
    _ = string:length(Content),
    true.

-file("src/api/route_handlers.gleam", 980).
-spec log_invalid_submission_form() -> boolean().
log_invalid_submission_form() ->
    false.

-file("src/api/route_handlers.gleam", 984).
-spec log_submission_success() -> boolean().
log_submission_success() ->
    true.

-file("src/api/route_handlers.gleam", 988).
-spec log_submission_error() -> boolean().
log_submission_error() ->
    false.

-file("src/api/route_handlers.gleam", 960).
-spec handle_submission_result({ok, types:uuid()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_submission_result(Result) ->
    case Result of
        {ok, Submission_id} ->
            _ = log_submission_success(),
            Encoded_identifier = serialize_identifier(Submission_id),
            construct_keyed_response(
                <<"post_id"/utf8>>,
                gleam@json:string(Encoded_identifier),
                201
            );

        {error, Error_msg} ->
            _ = log_submission_error(),
            construct_error_response(Error_msg, 400)
    end.

-file("src/api/route_handlers.gleam", 914).
-spec process_content_submission(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_content_submission(Incoming, Command_channel, Board_identifier) ->
    wisp:require_method(
        Incoming,
        post,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Author_identity) ->
                    wisp:require_form(
                        Incoming,
                        fun(Form_data) ->
                            _ = inspect_submission_form(Form_data),
                            case api@middleware:extract_form_parameters(
                                Form_data,
                                [<<"title"/utf8>>, <<"content"/utf8>>]
                            ) of
                                {ok, [Submission_title, Submission_content]} ->
                                    _ = sanitize_submission_data(
                                        Submission_title,
                                        Submission_content
                                    ),
                                    Submission_result = gleam@erlang@process:call(
                                        Command_channel,
                                        100000,
                                        fun(Response_handler) ->
                                            {publish_submission,
                                                Author_identity,
                                                Board_identifier,
                                                Submission_content,
                                                Submission_title,
                                                Response_handler}
                                        end
                                    ),
                                    handle_submission_result(Submission_result);

                                _ ->
                                    _ = log_invalid_submission_form(),
                                    wisp:bad_request(
                                        <<"Form parameters are invalid"/utf8>>
                                    )
                            end
                        end
                    )
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 1040).
-spec inspect_voting_form(wisp:form_data()) -> boolean().
inspect_voting_form(Form) ->
    _ = erlang:element(2, Form),
    true.

-file("src/api/route_handlers.gleam", 1044).
-spec sanitize_voting_data(binary(), binary()) -> boolean().
sanitize_voting_data(Board, Vote) ->
    _ = string:length(Board),
    _ = string:length(Vote),
    true.

-file("src/api/route_handlers.gleam", 1058).
-spec validate_vote_string(binary()) -> boolean().
validate_vote_string(Vote) ->
    (Vote =:= <<"upvote"/utf8>>) orelse (Vote =:= <<"downvote"/utf8>>).

-file("src/api/route_handlers.gleam", 1049).
-spec parse_vote_direction(binary()) -> types:vote_type().
parse_vote_direction(Direction_str) ->
    Normalized = string:lowercase(gleam@string:trim(Direction_str)),
    _ = validate_vote_string(Normalized),
    case Normalized of
        <<"upvote"/utf8>> ->
            upvote;

        <<"downvote"/utf8>> ->
            downvote;

        _ ->
            upvote
    end.

-file("src/api/route_handlers.gleam", 1061).
-spec validate_submission_uuid(types:uuid()) -> boolean().
validate_submission_uuid(Uid) ->
    {uuid, Data} = Uid,
    erlang:byte_size(Data) =:= 16.

-file("src/api/route_handlers.gleam", 1077).
-spec log_invalid_submission_id() -> boolean().
log_invalid_submission_id() ->
    false.

-file("src/api/route_handlers.gleam", 1080).
-spec log_invalid_voting_form() -> boolean().
log_invalid_voting_form() ->
    false.

-file("src/api/route_handlers.gleam", 1083).
-spec log_voting_success() -> boolean().
log_voting_success() ->
    true.

-file("src/api/route_handlers.gleam", 1086).
-spec log_voting_error() -> boolean().
log_voting_error() ->
    false.

-file("src/api/route_handlers.gleam", 1065).
-spec handle_voting_result({ok, binary()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_voting_result(Result) ->
    case Result of
        {ok, Success_msg} ->
            _ = log_voting_success(),
            construct_success_response(Success_msg, 200);

        {error, Error_msg} ->
            _ = log_voting_error(),
            construct_error_response(Error_msg, 400)
    end.

-file("src/api/route_handlers.gleam", 992).
-spec process_voting_action(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_voting_action(Incoming, Command_channel, Encoded_submission_id) ->
    wisp:require_method(
        Incoming,
        post,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Voter_identity) ->
                    wisp:require_form(
                        Incoming,
                        fun(Form_data) ->
                            _ = inspect_voting_form(Form_data),
                            Board_result = gleam@list:key_find(
                                erlang:element(2, Form_data),
                                <<"subreddit"/utf8>>
                            ),
                            Vote_result = gleam@list:key_find(
                                erlang:element(2, Form_data),
                                <<"vote"/utf8>>
                            ),
                            case {Board_result, Vote_result} of
                                {{ok, Board_name}, {ok, Vote_direction_str}} ->
                                    _ = sanitize_voting_data(
                                        Board_name,
                                        Vote_direction_str
                                    ),
                                    Vote_type = parse_vote_direction(
                                        Vote_direction_str
                                    ),
                                    case parse_encoded_identifier(
                                        Encoded_submission_id
                                    ) of
                                        {ok, Submission_uuid} ->
                                            _ = validate_submission_uuid(
                                                Submission_uuid
                                            ),
                                            Voting_result = gleam@erlang@process:call(
                                                Command_channel,
                                                100000,
                                                fun(Response_handler) ->
                                                    {cast_vote,
                                                        Board_name,
                                                        Voter_identity,
                                                        Submission_uuid,
                                                        Vote_type,
                                                        Response_handler}
                                                end
                                            ),
                                            handle_voting_result(Voting_result);

                                        {error, _} ->
                                            _ = log_invalid_submission_id(),
                                            wisp:bad_request(
                                                <<"Invalid post id"/utf8>>
                                            )
                                    end;

                                {_, _} ->
                                    _ = log_invalid_voting_form(),
                                    wisp:bad_request(
                                        <<"Form parameters are invalid"/utf8>>
                                    )
                            end
                        end
                    )
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 1134).
-spec inspect_response_form(wisp:form_data()) -> boolean().
inspect_response_form(Form) ->
    _ = erlang:element(2, Form),
    true.

-file("src/api/route_handlers.gleam", 1143).
-spec validate_response_length(binary()) -> boolean().
validate_response_length(Text) ->
    Length = string:length(Text),
    (Length > 0) andalso (Length =< 10000).

-file("src/api/route_handlers.gleam", 1138).
-spec sanitize_response_text(binary()) -> binary().
sanitize_response_text(Text) ->
    Trimmed = gleam@string:trim(Text),
    _ = validate_response_length(Trimmed),
    Trimmed.

-file("src/api/route_handlers.gleam", 1147).
-spec verify_submission_reference(types:uuid()) -> boolean().
verify_submission_reference(Uid) ->
    {uuid, Data} = Uid,
    erlang:byte_size(Data) =:= 16.

-file("src/api/route_handlers.gleam", 1166).
-spec log_invalid_post_reference() -> boolean().
log_invalid_post_reference() ->
    false.

-file("src/api/route_handlers.gleam", 1169).
-spec log_invalid_response_form() -> boolean().
log_invalid_response_form() ->
    false.

-file("src/api/route_handlers.gleam", 1172).
-spec log_response_success() -> boolean().
log_response_success() ->
    true.

-file("src/api/route_handlers.gleam", 1175).
-spec log_response_error() -> boolean().
log_response_error() ->
    false.

-file("src/api/route_handlers.gleam", 1151).
-spec handle_response_submission_result({ok, types:uuid()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_response_submission_result(Result) ->
    case Result of
        {ok, Response_id} ->
            _ = log_response_success(),
            Encoded_id = serialize_identifier(Response_id),
            construct_keyed_response(
                <<"comment_id"/utf8>>,
                gleam@json:string(Encoded_id),
                201
            );

        {error, Error_msg} ->
            _ = log_response_error(),
            construct_error_response(Error_msg, 400)
    end.

-file("src/api/route_handlers.gleam", 1092).
-spec process_response_submission(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary(),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_response_submission(
    Incoming,
    Command_channel,
    Board_identifier,
    Encoded_submission_id
) ->
    wisp:require_method(
        Incoming,
        post,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Responder_identity) ->
                    wisp:require_form(
                        Incoming,
                        fun(Form_data) ->
                            _ = inspect_response_form(Form_data),
                            case api@middleware:extract_form_parameters(
                                Form_data,
                                [<<"content"/utf8>>]
                            ) of
                                {ok, [Response_content]} ->
                                    _ = sanitize_response_text(Response_content),
                                    case parse_encoded_identifier(
                                        Encoded_submission_id
                                    ) of
                                        {ok, Submission_uuid} ->
                                            _ = verify_submission_reference(
                                                Submission_uuid
                                            ),
                                            Response_result = gleam@erlang@process:call(
                                                Command_channel,
                                                100000,
                                                fun(Response_handler) ->
                                                    {post_reply,
                                                        Responder_identity,
                                                        Board_identifier,
                                                        Submission_uuid,
                                                        Response_content,
                                                        Response_handler}
                                                end
                                            ),
                                            handle_response_submission_result(
                                                Response_result
                                            );

                                        {error, _} ->
                                            _ = log_invalid_post_reference(),
                                            wisp:bad_request(
                                                <<"Invalid post_id"/utf8>>
                                            )
                                    end;

                                _ ->
                                    _ = log_invalid_response_form(),
                                    wisp:bad_request(
                                        <<"Form parameters are invalid"/utf8>>
                                    )
                            end
                        end
                    )
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 1218).
-spec inspect_nested_response_form(wisp:form_data()) -> boolean().
inspect_nested_response_form(Form) ->
    _ = erlang:element(2, Form),
    true.

-file("src/api/route_handlers.gleam", 1222).
-spec sanitize_nested_response_data(binary(), binary(), binary()) -> boolean().
sanitize_nested_response_data(Board, Submission, Content) ->
    _ = string:length(Board),
    _ = string:length(Submission),
    _ = string:length(Content),
    true.

-file("src/api/route_handlers.gleam", 1240).
-spec verify_binary_format(bitstring()) -> boolean().
verify_binary_format(Data) ->
    erlang:byte_size(Data) =:= 16.

-file("src/api/route_handlers.gleam", 1232).
-spec parse_nested_submission_id(binary()) -> {ok, types:uuid()} | {error, nil}.
parse_nested_submission_id(Encoded) ->
    _pipe = gleam_stdlib:percent_decode(Encoded),
    _pipe@1 = gleam@result:then(_pipe, fun gleam@bit_array:base64_decode/1),
    gleam@result:map(
        _pipe@1,
        fun(Binary_data) ->
            _ = verify_binary_format(Binary_data),
            {uuid, Binary_data}
        end
    ).

-file("src/api/route_handlers.gleam", 1282).
-spec validate_nested_uuids(types:uuid(), types:uuid()) -> boolean().
validate_nested_uuids(Parent, Submission) ->
    {uuid, Parent_data} = Parent,
    {uuid, Submission_data} = Submission,
    (erlang:byte_size(Parent_data) =:= 16) andalso (erlang:byte_size(
        Submission_data
    )
    =:= 16).

-file("src/api/route_handlers.gleam", 1303).
-spec log_invalid_nested_form() -> boolean().
log_invalid_nested_form() ->
    false.

-file("src/api/route_handlers.gleam", 1306).
-spec log_invalid_parent_id() -> boolean().
log_invalid_parent_id() ->
    false.

-file("src/api/route_handlers.gleam", 1309).
-spec log_invalid_nested_submission() -> boolean().
log_invalid_nested_submission() ->
    false.

-file("src/api/route_handlers.gleam", 1312).
-spec log_both_ids_invalid() -> boolean().
log_both_ids_invalid() ->
    false.

-file("src/api/route_handlers.gleam", 1315).
-spec log_nested_response_success() -> boolean().
log_nested_response_success() ->
    true.

-file("src/api/route_handlers.gleam", 1318).
-spec log_nested_response_error() -> boolean().
log_nested_response_error() ->
    false.

-file("src/api/route_handlers.gleam", 1288).
-spec handle_nested_response_result({ok, types:uuid()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_nested_response_result(Result) ->
    case Result of
        {ok, Response_id} ->
            _ = log_nested_response_success(),
            Encoded_id = serialize_identifier(Response_id),
            construct_keyed_response(
                <<"comment_id"/utf8>>,
                gleam@json:string(Encoded_id),
                201
            );

        {error, Error_msg} ->
            _ = log_nested_response_error(),
            construct_error_response(Error_msg, 400)
    end.

-file("src/api/route_handlers.gleam", 1243).
-spec handle_nested_response_parsing(
    {ok, types:uuid()} | {error, nil},
    {ok, types:uuid()} | {error, nil},
    binary(),
    binary(),
    binary(),
    gleam@erlang@process:subject(types:command())
) -> gleam@http@response:response(wisp:body()).
handle_nested_response_parsing(
    Parent_result,
    Submission_result,
    Replier,
    Board,
    Content,
    Channel
) ->
    case {Parent_result, Submission_result} of
        {{ok, Parent_uuid}, {ok, Submission_uuid}} ->
            _ = validate_nested_uuids(Parent_uuid, Submission_uuid),
            Nested_result = gleam@erlang@process:call(
                Channel,
                100000,
                fun(Response_handler) ->
                    {post_nested_reply,
                        Replier,
                        Board,
                        Submission_uuid,
                        Parent_uuid,
                        Content,
                        Response_handler}
                end
            ),
            handle_nested_response_result(Nested_result);

        {{error, _}, {ok, _}} ->
            _ = log_invalid_parent_id(),
            wisp:bad_request(<<"Invalid parent_comment_id"/utf8>>);

        {{ok, _}, {error, _}} ->
            _ = log_invalid_nested_submission(),
            wisp:bad_request(<<"Invalid post_id"/utf8>>);

        {{error, _}, {error, _}} ->
            _ = log_both_ids_invalid(),
            wisp:bad_request(<<"Invalid parent_comment_id and post_id"/utf8>>)
    end.

-file("src/api/route_handlers.gleam", 1178).
-spec process_nested_response(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command()),
    binary()
) -> gleam@http@response:response(wisp:body()).
process_nested_response(Incoming, Command_channel, Encoded_parent_id) ->
    wisp:require_method(
        Incoming,
        post,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Replier_identity) ->
                    wisp:require_form(
                        Incoming,
                        fun(Form_data) ->
                            _ = inspect_nested_response_form(Form_data),
                            case api@middleware:extract_form_parameters(
                                Form_data,
                                [<<"subreddit"/utf8>>,
                                    <<"post_id"/utf8>>,
                                    <<"content"/utf8>>]
                            ) of
                                {ok,
                                    [Board_name,
                                        Encoded_submission,
                                        Reply_content]} ->
                                    _ = sanitize_nested_response_data(
                                        Board_name,
                                        Encoded_submission,
                                        Reply_content
                                    ),
                                    Parent_parse_result = parse_encoded_identifier(
                                        Encoded_parent_id
                                    ),
                                    Submission_parse_result = parse_nested_submission_id(
                                        Encoded_submission
                                    ),
                                    handle_nested_response_parsing(
                                        Parent_parse_result,
                                        Submission_parse_result,
                                        Replier_identity,
                                        Board_name,
                                        Reply_content,
                                        Command_channel
                                    );

                                _ ->
                                    _ = log_invalid_nested_form(),
                                    wisp:bad_request(
                                        <<"Form parameters are invalid"/utf8>>
                                    )
                            end
                        end
                    )
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 1353).
-spec inspect_message_form(wisp:form_data()) -> boolean().
inspect_message_form(Form) ->
    _ = erlang:element(2, Form),
    true.

-file("src/api/route_handlers.gleam", 1357).
-spec sanitize_message_data(binary(), binary(), binary()) -> boolean().
sanitize_message_data(Sender, Recipient, Content) ->
    _ = string:length(Sender),
    _ = string:length(Recipient),
    _ = string:length(Content),
    Sender /= Recipient.

-file("src/api/route_handlers.gleam", 1381).
-spec log_invalid_message_form() -> boolean().
log_invalid_message_form() ->
    false.

-file("src/api/route_handlers.gleam", 1384).
-spec log_message_sent() -> boolean().
log_message_sent() ->
    true.

-file("src/api/route_handlers.gleam", 1367).
-spec handle_message_transmission_result({ok, binary()} | {error, binary()}) -> gleam@http@response:response(wisp:body()).
handle_message_transmission_result(Result) ->
    case Result of
        {ok, Success_msg} ->
            _ = log_message_sent(),
            construct_success_response(Success_msg, 200);

        {error, Error_msg} ->
            _ = log_message_error(),
            construct_error_response(Error_msg, 400)
    end.

-file("src/api/route_handlers.gleam", 1324).
-spec process_private_message_transmission(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command())
) -> gleam@http@response:response(wisp:body()).
process_private_message_transmission(Incoming, Command_channel) ->
    wisp:require_method(
        Incoming,
        post,
        fun() ->
            api@middleware:enforce_authentication(
                Incoming,
                fun(Sender_identity) ->
                    wisp:require_form(
                        Incoming,
                        fun(Form_data) ->
                            _ = inspect_message_form(Form_data),
                            case api@middleware:extract_form_parameters(
                                Form_data,
                                [<<"to"/utf8>>, <<"content"/utf8>>]
                            ) of
                                {ok, [Recipient_identity, Message_content]} ->
                                    _ = sanitize_message_data(
                                        Sender_identity,
                                        Recipient_identity,
                                        Message_content
                                    ),
                                    Transmission_result = gleam@erlang@process:call(
                                        Command_channel,
                                        100000,
                                        fun(Response_handler) ->
                                            {transmit_message,
                                                Sender_identity,
                                                Recipient_identity,
                                                Message_content,
                                                Response_handler}
                                        end
                                    ),
                                    handle_message_transmission_result(
                                        Transmission_result
                                    );

                                _ ->
                                    _ = log_invalid_message_form(),
                                    wisp:bad_request(
                                        <<"Form parameters are invalid"/utf8>>
                                    )
                            end
                        end
                    )
                end
            )
        end
    ).

-file("src/api/route_handlers.gleam", 1399).
-spec inspect_request_path(list(binary())) -> boolean().
inspect_request_path(Components) ->
    _ = erlang:length(Components),
    true.

-file("src/api/route_handlers.gleam", 1490).
-spec log_root_access() -> boolean().
log_root_access() ->
    true.

-file("src/api/route_handlers.gleam", 1493).
-spec log_user_registration_route() -> boolean().
log_user_registration_route() ->
    true.

-file("src/api/route_handlers.gleam", 1496).
-spec log_feed_route(binary()) -> boolean().
log_feed_route(Identity) ->
    _ = string:length(Identity),
    true.

-file("src/api/route_handlers.gleam", 1500).
-spec log_messages_route(binary()) -> boolean().
log_messages_route(Identity) ->
    _ = string:length(Identity),
    true.

-file("src/api/route_handlers.gleam", 1504).
-spec log_karma_route(binary()) -> boolean().
log_karma_route(Identity) ->
    _ = string:length(Identity),
    true.

-file("src/api/route_handlers.gleam", 1508).
-spec log_subscription_route(binary(), binary()) -> boolean().
log_subscription_route(Identity, Board) ->
    _ = string:length(Identity),
    _ = string:length(Board),
    true.

-file("src/api/route_handlers.gleam", 1513).
-spec log_community_creation_route() -> boolean().
log_community_creation_route() ->
    true.

-file("src/api/route_handlers.gleam", 1516).
-spec log_submission_route(binary()) -> boolean().
log_submission_route(Board) ->
    _ = string:length(Board),
    true.

-file("src/api/route_handlers.gleam", 1520).
-spec log_response_route(binary(), binary()) -> boolean().
log_response_route(Board, Submission) ->
    _ = string:length(Board),
    _ = string:length(Submission),
    true.

-file("src/api/route_handlers.gleam", 1525).
-spec log_member_count_route(binary()) -> boolean().
log_member_count_route(Board) ->
    _ = string:length(Board),
    true.

-file("src/api/route_handlers.gleam", 1529).
-spec log_voting_route(binary()) -> boolean().
log_voting_route(Submission) ->
    _ = string:length(Submission),
    true.

-file("src/api/route_handlers.gleam", 1533).
-spec log_nested_response_route(binary()) -> boolean().
log_nested_response_route(Response) ->
    _ = string:length(Response),
    true.

-file("src/api/route_handlers.gleam", 1537).
-spec log_messaging_route() -> boolean().
log_messaging_route() ->
    true.

-file("src/api/route_handlers.gleam", 1540).
-spec log_identity_search_route() -> boolean().
log_identity_search_route() ->
    true.

-file("src/api/route_handlers.gleam", 1543).
-spec log_community_search_route() -> boolean().
log_community_search_route() ->
    true.

-file("src/api/route_handlers.gleam", 1546).
-spec log_not_found_route() -> boolean().
log_not_found_route() ->
    false.

-file("src/api/route_handlers.gleam", 1403).
-spec route_to_handler(
    list(binary()),
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command())
) -> gleam@http@response:response(wisp:body()).
route_to_handler(Path, Req, Channel) ->
    case Path of
        [] ->
            _ = log_root_access(),
            _pipe = wisp:ok(),
            wisp:html_body(_pipe, <<"<h1>Reddit Engine running.</h1>"/utf8>>);

        [<<"users"/utf8>>] ->
            _ = log_user_registration_route(),
            process_account_registration(Req, Channel);

        [<<"users"/utf8>>, Identity, <<"feed"/utf8>>] ->
            _ = log_feed_route(Identity),
            process_feed_retrieval(Req, Channel, Identity);

        [<<"users"/utf8>>, Identity@1, <<"dms"/utf8>>] ->
            _ = log_messages_route(Identity@1),
            process_message_retrieval(Req, Channel, Identity@1);

        [<<"users"/utf8>>, Identity@2, <<"karma"/utf8>>] ->
            _ = log_karma_route(Identity@2),
            process_reputation_query(Req, Channel, Identity@2);

        [<<"users"/utf8>>, Identity@3, <<"subscriptions"/utf8>>, Board] ->
            _ = log_subscription_route(Identity@3, Board),
            process_subscription_modification(Req, Channel, Identity@3, Board);

        [<<"subreddits"/utf8>>] ->
            _ = log_community_creation_route(),
            process_community_creation(Req, Channel);

        [<<"subreddits"/utf8>>, Board@1, <<"posts"/utf8>>] ->
            _ = log_submission_route(Board@1),
            process_content_submission(Req, Channel, Board@1);

        [<<"subreddits"/utf8>>,
            Board@2,
            <<"posts"/utf8>>,
            Submission,
            <<"comments"/utf8>>] ->
            _ = log_response_route(Board@2, Submission),
            process_response_submission(Req, Channel, Board@2, Submission);

        [<<"subreddits"/utf8>>, Board@3, <<"members"/utf8>>] ->
            _ = log_member_count_route(Board@3),
            process_membership_count_query(Req, Channel, Board@3);

        [<<"posts"/utf8>>, Submission@1, <<"votes"/utf8>>] ->
            _ = log_voting_route(Submission@1),
            process_voting_action(Req, Channel, Submission@1);

        [<<"comments"/utf8>>, Response, <<"replies"/utf8>>] ->
            _ = log_nested_response_route(Response),
            process_nested_response(Req, Channel, Response);

        [<<"dms"/utf8>>] ->
            _ = log_messaging_route(),
            process_private_message_transmission(Req, Channel);

        [<<"search"/utf8>>, <<"usernames"/utf8>>] ->
            _ = log_identity_search_route(),
            process_identity_search(Req, Channel);

        [<<"search"/utf8>>, <<"subreddits"/utf8>>] ->
            _ = log_community_search_route(),
            process_community_search(Req, Channel);

        _ ->
            _ = log_not_found_route(),
            wisp:not_found()
    end.

-file("src/api/route_handlers.gleam", 1390).
-spec dispatch_request(
    gleam@http@request:request(wisp@internal:connection()),
    gleam@erlang@process:subject(types:command())
) -> gleam@http@response:response(wisp:body()).
dispatch_request(Incoming, System_channel) ->
    api@middleware:request_pipeline(
        Incoming,
        fun(Incoming@1) ->
            Path_components = fun gleam@http@request:path_segments/1(Incoming@1),
            _ = inspect_request_path(Path_components),
            route_to_handler(Path_components, Incoming@1, System_channel)
        end
    ).
