-module(types).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/types.gleam").
-export([uuid_gen/0]).
-export_type([account/0, state/0, command/0, direct_message/0, subreddit/0, submission/0, reply/0, uuid/0, vote_type/0]).

-type account() :: {account,
        binary(),
        integer(),
        integer(),
        gleam@set:set(binary()),
        list(direct_message())}.

-type state() :: {state,
        gleam@erlang@process:subject(command()),
        gleam@dict:dict(binary(), account()),
        gleam@dict:dict(binary(), subreddit())}.

-type command() :: {register_account,
        binary(),
        gleam@erlang@process:subject(boolean())} |
    {establish_board,
        binary(),
        binary(),
        binary(),
        gleam@erlang@process:subject({ok, binary()} | {error, binary()})} |
    {subscribe_to_board,
        binary(),
        binary(),
        gleam@erlang@process:subject({ok, binary()} | {error, binary()})} |
    {unsubscribe_from_board,
        binary(),
        binary(),
        gleam@erlang@process:subject({ok, binary()} | {error, binary()})} |
    {publish_submission,
        binary(),
        binary(),
        binary(),
        binary(),
        gleam@erlang@process:subject({ok, uuid()} | {error, binary()})} |
    {post_reply,
        binary(),
        binary(),
        uuid(),
        binary(),
        gleam@erlang@process:subject({ok, uuid()} | {error, binary()})} |
    {post_nested_reply,
        binary(),
        binary(),
        uuid(),
        uuid(),
        binary(),
        gleam@erlang@process:subject({ok, uuid()} | {error, binary()})} |
    {cast_vote,
        binary(),
        binary(),
        uuid(),
        vote_type(),
        gleam@erlang@process:subject({ok, binary()} | {error, binary()})} |
    {retrieve_feed,
        binary(),
        gleam@erlang@process:subject({ok, list({binary(), submission()})} |
            {error, binary()})} |
    {retrieve_messages,
        binary(),
        gleam@erlang@process:subject({ok, list(direct_message())} |
            {error, binary()})} |
    {transmit_message,
        binary(),
        binary(),
        binary(),
        gleam@erlang@process:subject({ok, binary()} | {error, binary()})} |
    {calculate_reputation,
        binary(),
        binary(),
        gleam@erlang@process:subject({ok, integer()} | {error, binary()})} |
    {count_board_members,
        binary(),
        gleam@erlang@process:subject({ok, integer()} | {error, binary()})} |
    {find_boards, binary(), gleam@erlang@process:subject(list(binary()))} |
    {search_subreddits,
        binary(),
        gleam@erlang@process:subject(list({binary(), binary()}))}.

-type direct_message() :: {direct_message,
        binary(),
        binary(),
        binary(),
        gleam@time@timestamp:timestamp()}.

-type subreddit() :: {subreddit,
        binary(),
        binary(),
        gleam@set:set(binary()),
        list(submission())}.

-type submission() :: {post,
        uuid(),
        binary(),
        binary(),
        binary(),
        gleam@dict:dict(uuid(), reply()),
        integer(),
        integer(),
        gleam@time@timestamp:timestamp()}.

-type reply() :: {comment,
        uuid(),
        binary(),
        gleam@option:option(uuid()),
        binary(),
        gleam@time@timestamp:timestamp(),
        integer(),
        integer()}.

-type uuid() :: {uuid, bitstring()}.

-type vote_type() :: upvote | downvote.

-file("src/types.gleam", 153).
-spec uuid_gen() -> uuid().
uuid_gen() ->
    {A@1, B@1, C@1} = case crypto:strong_rand_bytes(16) of
        <<A:48, _:4, B:12, _:2, C:62>> -> {A, B, C};
        _assert_fail ->
            erlang:error(#{gleam_error => let_assert,
                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                        file => <<?FILEPATH/utf8>>,
                        module => <<"types"/utf8>>,
                        function => <<"uuid_gen"/utf8>>,
                        line => 154,
                        value => _assert_fail,
                        start => 3283,
                        'end' => 3391,
                        pattern_start => 3294,
                        pattern_end => 3354})
    end,
    Value = <<A@1:48, 4:4, B@1:12, 2:2, C@1:62>>,
    {uuid, Value}.
