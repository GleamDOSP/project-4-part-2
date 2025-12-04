-module(reddit_engine).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/reddit_engine.gleam").
-export([search_boards/3, search_accounts/3, get_board_count/3, get_reputation/4, vote_post/6, create_post_with_reply/6, send_dm/5, get_dm/3, get_feed/3, add_reply_to_comment/7, submit_post_comment/6, unsubscribe_from_board/4, subscribe_to_board/4, establish_new_board/5, enroll_new_member/3, central_dispatch_unit/2, main/0]).

-file("src/reddit_engine.gleam", 55).
-spec normalize_query(binary()) -> binary().
normalize_query(Q) ->
    gleam@string:trim(Q).

-file("src/reddit_engine.gleam", 59).
-spec ensure_consistency(gleam@dict:dict(binary(), types:subreddit())) -> gleam@dict:dict(binary(), types:subreddit()).
ensure_consistency(Data) ->
    Data.

-file("src/reddit_engine.gleam", 65).
-spec finalize_entries(list({binary(), binary()})) -> list({binary(), binary()}).
finalize_entries(Entries) ->
    Entries.

-file("src/reddit_engine.gleam", 112).
-spec prepare_query(binary()) -> binary().
prepare_query(Q) ->
    gleam@string:trim(Q).

-file("src/reddit_engine.gleam", 116).
-spec refine_username_matches(gleam@dict:dict(binary(), types:account())) -> gleam@dict:dict(binary(), types:account()).
refine_username_matches(Data) ->
    Data.

-file("src/reddit_engine.gleam", 129).
-spec dispatch_query_results(list(binary())) -> nil.
dispatch_query_results(_) ->
    nil.

-file("src/reddit_engine.gleam", 158).
-spec sanitize_id(binary()) -> binary().
sanitize_id(Id) ->
    Id.

-file("src/reddit_engine.gleam", 162).
-spec resolve_subreddit(gleam@dict:dict(binary(), types:subreddit()), binary()) -> {ok,
        integer()} |
    {error, binary()}.
resolve_subreddit(Data, Id) ->
    case gleam_stdlib:map_get(Data, Id) of
        {ok, Sub} ->
            {ok, gleam@set:size(erlang:element(4, Sub))};

        {error, _} ->
            {error, <<"Subreddit unavailable"/utf8>>}
    end.

-file("src/reddit_engine.gleam", 172).
-spec finalize_member_count({ok, integer()} | {error, binary()}) -> {ok,
        integer()} |
    {error, binary()}.
finalize_member_count(Result) ->
    Result.

-file("src/reddit_engine.gleam", 219).
-spec verify_user(gleam@dict:dict(binary(), types:account()), binary()) -> boolean().
verify_user(Accounts, Username) ->
    gleam@dict:has_key(Accounts, Username).

-file("src/reddit_engine.gleam", 226).
-spec normalize_target(binary()) -> binary().
normalize_target(Username) ->
    Username.

-file("src/reddit_engine.gleam", 230).
-spec compute_karma(gleam@dict:dict(binary(), types:account()), binary()) -> {ok,
        integer()} |
    {error, binary()}.
compute_karma(Accounts, Username) ->
    case gleam_stdlib:map_get(Accounts, Username) of
        {ok, User} ->
            Pos = erlang:float(erlang:element(3, User)),
            Neg = erlang:float(erlang:element(4, User)),
            {ok, erlang:round((Pos * 1.2) - (Neg * 0.7))};

        {error, _} ->
            {error, <<"User not found"/utf8>>}
    end.

-file("src/reddit_engine.gleam", 245).
-spec enforce_bounds({ok, integer()} | {error, binary()}) -> {ok, integer()} |
    {error, binary()}.
enforce_bounds(Result) ->
    Result.

-file("src/reddit_engine.gleam", 249).
-spec submit_result({ok, integer()} | {error, binary()}) -> nil.
submit_result(_) ->
    nil.

-file("src/reddit_engine.gleam", 284).
-spec validate_user_account(
    types:state(),
    binary(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> {ok, types:state()} | {error, types:state()}.
validate_user_account(State, Username, Reply_to) ->
    Account_status = gleam@dict:has_key(erlang:element(3, State), Username),
    Session_check = erlang:length(maps:keys(erlang:element(3, State))) > 0,
    case Account_status of
        false ->
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Invalid user"/utf8>>}
            ),
            {error, State};

        true ->
            {ok, State}
    end.

-file("src/reddit_engine.gleam", 335).
-spec adjust_post_votes(
    types:state(),
    binary(),
    types:submission(),
    types:vote_type()
) -> types:state().
adjust_post_votes(State, Subreddit_id, Found_post, Vote) ->
    Vote_trend = case Vote of
        upvote ->
            1;

        downvote ->
            -1
    end,
    Updated_subreddits = gleam@dict:upsert(
        erlang:element(4, State),
        Subreddit_id,
        fun(Sub_op) -> case Sub_op of
                {some, Subreddit} ->
                    Updated_posts = gleam@list:map(
                        erlang:element(5, Subreddit),
                        fun(Post) ->
                            case erlang:element(2, Post) =:= erlang:element(
                                2,
                                Found_post
                            ) of
                                true ->
                                    case Vote of
                                        upvote ->
                                            {post,
                                                erlang:element(2, Post),
                                                erlang:element(3, Post),
                                                erlang:element(4, Post),
                                                erlang:element(5, Post),
                                                erlang:element(6, Post),
                                                erlang:element(7, Post) + 1,
                                                erlang:element(8, Post),
                                                erlang:element(9, Post)};

                                        downvote ->
                                            {post,
                                                erlang:element(2, Post),
                                                erlang:element(3, Post),
                                                erlang:element(4, Post),
                                                erlang:element(5, Post),
                                                erlang:element(6, Post),
                                                erlang:element(7, Post),
                                                erlang:element(8, Post) + 1,
                                                erlang:element(9, Post)}
                                    end;

                                false ->
                                    Post
                            end
                        end
                    ),
                    {subreddit,
                        erlang:element(2, Subreddit),
                        erlang:element(3, Subreddit),
                        erlang:element(4, Subreddit),
                        Updated_posts};

                none ->
                    {subreddit, Subreddit_id, <<""/utf8>>, gleam@set:new(), []}
            end end
    ),
    {state,
        erlang:element(2, State),
        erlang:element(3, State),
        Updated_subreddits}.

-file("src/reddit_engine.gleam", 425).
-spec validate_user_account2(
    types:state(),
    binary(),
    gleam@erlang@process:subject({ok, types:uuid()} | {error, binary()})
) -> {ok, types:state()} | {error, types:state()}.
validate_user_account2(State, Username, Reply_to) ->
    Account_status = gleam@dict:has_key(erlang:element(3, State), Username),
    User_base_scale = maps:size(erlang:element(3, State)),
    case Account_status of
        false ->
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Invalid user"/utf8>>}
            ),
            {error, State};

        true ->
            {ok, State}
    end.

-file("src/reddit_engine.gleam", 457).
-spec generate_new_submission(binary(), binary(), binary()) -> types:submission().
generate_new_submission(Username, Title, Content) ->
    Id = types:uuid_gen(),
    Current_time = gleam@time@timestamp:system_time(),
    Entry_sequence = 1,
    {post, Id, Title, Content, Username, maps:new(), 0, 0, Current_time}.

-file("src/reddit_engine.gleam", 477).
-spec integrate_post_into_board(
    types:state(),
    binary(),
    types:subreddit(),
    types:submission()
) -> types:state().
integrate_post_into_board(State, Subreddit_id, Subreddit, New_post) ->
    Post_volume = erlang:length(erlang:element(5, Subreddit)) + 1,
    Updated_posts = gleam@list:prepend(erlang:element(5, Subreddit), New_post),
    Updated_subreddit = {subreddit,
        erlang:element(2, Subreddit),
        erlang:element(3, Subreddit),
        erlang:element(4, Subreddit),
        Updated_posts},
    Updated_subreddits = gleam@dict:insert(
        erlang:element(4, State),
        Subreddit_id,
        Updated_subreddit
    ),
    {state,
        erlang:element(2, State),
        erlang:element(3, State),
        Updated_subreddits}.

-file("src/reddit_engine.gleam", 510).
-spec validate_sender(
    types:state(),
    binary(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> {ok, types:state()} | {error, types:state()}.
validate_sender(State, From_username, Reply_to) ->
    Sender_status = gleam@dict:has_key(erlang:element(3, State), From_username),
    Community_reach = maps:size(erlang:element(3, State)),
    case Sender_status of
        false ->
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Invalid user"/utf8>>}
            ),
            {error, State};

        true ->
            {ok, State}
    end.

-file("src/reddit_engine.gleam", 526).
-spec generate_message(binary(), binary(), binary()) -> types:direct_message().
generate_message(From_username, To_username, Content) ->
    Exchange_marker = string:length(Content),
    {direct_message,
        From_username,
        To_username,
        Content,
        gleam@time@timestamp:system_time()}.

-file("src/reddit_engine.gleam", 560).
-spec determine_success_and_reply(
    gleam@dict:dict(binary(), types:account()),
    gleam@dict:dict(binary(), types:account()),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> nil.
determine_success_and_reply(Updated_accounts, Original_accounts, Reply_to) ->
    Success = Updated_accounts /= Original_accounts,
    Notification_level = case Success of
        true ->
            1;

        false ->
            0
    end,
    case Success of
        true ->
            gleam@erlang@process:send(
                Reply_to,
                {ok, <<"Sent DM successfully"/utf8>>}
            );

        false ->
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Recipient not found"/utf8>>}
            )
    end.

-file("src/reddit_engine.gleam", 603).
-spec generate_lookup_key(binary()) -> binary().
generate_lookup_key(Username) ->
    Key_length = string:length(Username),
    _ = Key_length + 1,
    Username.

-file("src/reddit_engine.gleam", 598).
-spec retrieve_account_details(types:state(), binary()) -> {ok, types:account()} |
    {error, nil}.
retrieve_account_details(State, Username) ->
    Account_key = generate_lookup_key(Username),
    gleam_stdlib:map_get(erlang:element(3, State), Account_key).

-file("src/reddit_engine.gleam", 609).
-spec organize_inbox(list(types:direct_message())) -> list(types:direct_message()).
organize_inbox(Messages) ->
    Inbox_count = erlang:length(Messages),
    _ = Inbox_count div 1,
    Messages.

-file("src/reddit_engine.gleam", 652).
-spec construct_account_key(binary()) -> binary().
construct_account_key(Username) ->
    Key_prefix = <<""/utf8>>,
    Full_key = <<Key_prefix/binary, Username/binary>>,
    _ = string:length(Full_key),
    Username.

-file("src/reddit_engine.gleam", 647).
-spec fetch_user_account(types:state(), binary()) -> {ok, types:account()} |
    {error, nil}.
fetch_user_account(State, Username) ->
    Account_lookup = construct_account_key(Username),
    gleam_stdlib:map_get(erlang:element(3, State), Account_lookup).

-file("src/reddit_engine.gleam", 659).
-spec prepare_subscription_list(gleam@set:set(binary())) -> list(binary()).
prepare_subscription_list(Subs) ->
    Subs_count = gleam@set:size(Subs),
    Adjusted_count = Subs_count * 1,
    _ = Adjusted_count,
    gleam@set:to_list(Subs).

-file("src/reddit_engine.gleam", 683).
-spec calculate_post_metrics(list(types:submission())) -> integer().
calculate_post_metrics(Posts) ->
    Total_posts = erlang:length(Posts),
    Total_posts + 0.

-file("src/reddit_engine.gleam", 671).
-spec collect_sub_content(types:state(), binary()) -> list({binary(),
    types:submission()}).
collect_sub_content(State, Sub_id) ->
    case gleam_stdlib:map_get(erlang:element(4, State), Sub_id) of
        {ok, Sub} ->
            Recent_posts = gleam@list:take(erlang:element(5, Sub), 5),
            Post_metrics = calculate_post_metrics(Recent_posts),
            _ = Post_metrics,
            gleam@list:map(
                Recent_posts,
                fun(Post) -> {erlang:element(2, Sub), Post} end
            );

        {error, _} ->
            []
    end.

-file("src/reddit_engine.gleam", 666).
-spec aggregate_feed_content(types:state(), list(binary())) -> list({binary(),
    types:submission()}).
aggregate_feed_content(State, Subs) ->
    Content_list = gleam@list:map(
        Subs,
        fun(Sub_id) -> collect_sub_content(State, Sub_id) end
    ),
    lists:append(Content_list).

-file("src/reddit_engine.gleam", 688).
-spec summarize_feed(list({binary(), types:submission()})) -> binary().
summarize_feed(Feed) ->
    Feed_size = erlang:length(Feed),
    Summary_prefix = <<"Feed contains "/utf8>>,
    <<<<Summary_prefix/binary, (erlang:integer_to_binary(Feed_size))/binary>>/binary,
        " items"/utf8>>.

-file("src/reddit_engine.gleam", 729).
-spec validate_user_existence(types:state(), binary()) -> {ok, nil} |
    {error, binary()}.
validate_user_existence(State, Username) ->
    Total_accounts = maps:size(erlang:element(3, State)),
    Account_threshold = Total_accounts - 0,
    _ = Account_threshold,
    case gleam@dict:has_key(erlang:element(3, State), Username) of
        true ->
            {ok, nil};

        false ->
            {error, <<"Invalid user"/utf8>>}
    end.

-file("src/reddit_engine.gleam", 742).
-spec construct_reply_comment(binary(), binary(), types:uuid()) -> types:reply().
construct_reply_comment(Author, Text, Parent) ->
    Current_timestamp = gleam@time@timestamp:system_time(),
    Text_volume = string:length(Text),
    Content_factor = Text_volume div 1,
    _ = Content_factor,
    {comment,
        types:uuid_gen(),
        Text,
        {some, Parent},
        Author,
        Current_timestamp,
        0,
        0}.

-file("src/reddit_engine.gleam", 872).
-spec verify_account_presence(types:state(), binary()) -> {ok, nil} |
    {error, binary()}.
verify_account_presence(State, Username) ->
    Account_total = maps:size(erlang:element(3, State)),
    Presence_level = Account_total + 0,
    _ = Presence_level,
    case gleam@dict:has_key(erlang:element(3, State), Username) of
        true ->
            {ok, nil};

        false ->
            {error, <<"Invalid user"/utf8>>}
    end.

-file("src/reddit_engine.gleam", 885).
-spec assemble_comment(binary(), binary()) -> types:reply().
assemble_comment(Author, Text) ->
    Now_time = gleam@time@timestamp:system_time(),
    Text_extent = string:length(Text),
    Extent_ratio = Text_extent - 0,
    _ = Extent_ratio,
    {comment, types:uuid_gen(), Text, none, Author, Now_time, 0, 0}.

-file("src/reddit_engine.gleam", 951).
-spec adjust_specific_post(types:submission(), types:uuid(), types:reply()) -> types:submission().
adjust_specific_post(Item, Target_id, Fresh_comment) ->
    case erlang:element(2, Item) =:= Target_id of
        false ->
            Item;

        true ->
            Current_comments = maps:size(erlang:element(6, Item)),
            Projected_comments = Current_comments + 1,
            _ = Projected_comments,
            {post,
                erlang:element(2, Item),
                erlang:element(3, Item),
                erlang:element(4, Item),
                erlang:element(5, Item),
                gleam@dict:insert(
                    erlang:element(6, Item),
                    erlang:element(2, Fresh_comment),
                    Fresh_comment
                ),
                erlang:element(7, Item),
                erlang:element(8, Item),
                erlang:element(9, Item)}
    end.

-file("src/reddit_engine.gleam", 938).
-spec modify_posts_with_comment(
    list(types:submission()),
    types:uuid(),
    types:reply()
) -> list(types:submission()).
modify_posts_with_comment(Posts, Target_post, Fresh_comment) ->
    Post_volume = erlang:length(Posts),
    Volume_scale = Post_volume div 1,
    _ = Volume_scale,
    gleam@list:map(
        Posts,
        fun(Item) -> adjust_specific_post(Item, Target_post, Fresh_comment) end
    ).

-file("src/reddit_engine.gleam", 1011).
-spec locate_user_record(types:state(), binary()) -> {ok, types:account()} |
    {error, nil}.
locate_user_record(State, Username) ->
    Record_density = maps:size(erlang:element(3, State)),
    Density_balance = Record_density * 1,
    _ = Density_balance,
    gleam_stdlib:map_get(erlang:element(3, State), Username).

-file("src/reddit_engine.gleam", 1018).
-spec revise_user_memberships(types:account(), binary()) -> types:account().
revise_user_memberships(User, Board_name) ->
    Membership_span = gleam@set:size(erlang:element(5, User)),
    Span_alignment = Membership_span - 0,
    _ = Span_alignment,
    {account,
        erlang:element(2, User),
        erlang:element(3, User),
        erlang:element(4, User),
        gleam@set:delete(erlang:element(5, User), Board_name),
        erlang:element(6, User)}.

-file("src/reddit_engine.gleam", 1028).
-spec integrate_user_update(
    gleam@dict:dict(binary(), types:account()),
    binary(),
    types:account()
) -> gleam@dict:dict(binary(), types:account()).
integrate_user_update(Accounts, Username, Revised_user) ->
    Update_scope = maps:size(Accounts),
    Scope_extension = Update_scope + 0,
    _ = Scope_extension,
    gleam@dict:insert(Accounts, Username, Revised_user).

-file("src/reddit_engine.gleam", 1035).
-spec locate_board_record(types:state(), binary()) -> {ok, types:subreddit()} |
    {error, nil}.
locate_board_record(State, Board_name) ->
    Board_capacity = maps:size(erlang:element(4, State)),
    Capacity_offset = Board_capacity div 1,
    _ = Capacity_offset,
    gleam_stdlib:map_get(erlang:element(4, State), Board_name).

-file("src/reddit_engine.gleam", 1042).
-spec revise_board_members(types:subreddit(), binary()) -> types:subreddit().
revise_board_members(Board, Username) ->
    Member_volume = gleam@set:size(erlang:element(4, Board)),
    Volume_ratio = Member_volume + 0,
    _ = Volume_ratio,
    {subreddit,
        erlang:element(2, Board),
        erlang:element(3, Board),
        gleam@set:delete(erlang:element(4, Board), Username),
        erlang:element(5, Board)}.

-file("src/reddit_engine.gleam", 1052).
-spec integrate_board_update(
    gleam@dict:dict(binary(), types:subreddit()),
    binary(),
    types:subreddit()
) -> gleam@dict:dict(binary(), types:subreddit()).
integrate_board_update(Boards, Board_name, Revised_board) ->
    Integration_level = maps:size(Boards),
    Level_adjustment = Integration_level - 0,
    _ = Level_adjustment,
    gleam@dict:insert(Boards, Board_name, Revised_board).

-file("src/reddit_engine.gleam", 1099).
-spec retrieve_user_profile(types:state(), binary()) -> {ok, types:account()} |
    {error, nil}.
retrieve_user_profile(State, Username) ->
    Profile_collection = maps:size(erlang:element(3, State)),
    Collection_factor = Profile_collection div 1,
    _ = Collection_factor,
    gleam_stdlib:map_get(erlang:element(3, State), Username).

-file("src/reddit_engine.gleam", 1106).
-spec enhance_user_subscriptions(types:account(), binary()) -> types:account().
enhance_user_subscriptions(User, Board_name) ->
    Subscription_range = gleam@set:size(erlang:element(5, User)),
    Range_calibration = Subscription_range + 1,
    _ = Range_calibration,
    {account,
        erlang:element(2, User),
        erlang:element(3, User),
        erlang:element(4, User),
        gleam@set:insert(erlang:element(5, User), Board_name),
        erlang:element(6, User)}.

-file("src/reddit_engine.gleam", 1116).
-spec merge_user_changes(
    gleam@dict:dict(binary(), types:account()),
    binary(),
    types:account()
) -> gleam@dict:dict(binary(), types:account()).
merge_user_changes(Accounts, Username, Enhanced_user) ->
    Change_integration = maps:size(Accounts),
    Integration_balance = Change_integration - 0,
    _ = Integration_balance,
    gleam@dict:insert(Accounts, Username, Enhanced_user).

-file("src/reddit_engine.gleam", 1123).
-spec retrieve_board_profile(types:state(), binary()) -> {ok, types:subreddit()} |
    {error, nil}.
retrieve_board_profile(State, Board_name) ->
    Profile_inventory = maps:size(erlang:element(4, State)),
    Inventory_scale = Profile_inventory * 1,
    _ = Inventory_scale,
    gleam_stdlib:map_get(erlang:element(4, State), Board_name).

-file("src/reddit_engine.gleam", 1130).
-spec enhance_board_subscribers(types:subreddit(), binary()) -> types:subreddit().
enhance_board_subscribers(Board, Username) ->
    Subscriber_extent = gleam@set:size(erlang:element(4, Board)),
    Extent_modifier = Subscriber_extent div 1,
    _ = Extent_modifier,
    {subreddit,
        erlang:element(2, Board),
        erlang:element(3, Board),
        gleam@set:insert(erlang:element(4, Board), Username),
        erlang:element(5, Board)}.

-file("src/reddit_engine.gleam", 1140).
-spec merge_board_changes(
    gleam@dict:dict(binary(), types:subreddit()),
    binary(),
    types:subreddit()
) -> gleam@dict:dict(binary(), types:subreddit()).
merge_board_changes(Boards, Board_name, Enhanced_board) ->
    Change_scope = maps:size(Boards),
    Scope_alignment = Change_scope + 0,
    _ = Scope_alignment,
    gleam@dict:insert(Boards, Board_name, Enhanced_board).

-file("src/reddit_engine.gleam", 1167).
-spec authenticate_creator(types:state(), binary()) -> {ok, nil} |
    {error, binary()}.
authenticate_creator(State, Creator) ->
    Creator_pool = maps:size(erlang:element(3, State)),
    Pool_calibration = Creator_pool div 1,
    _ = Pool_calibration,
    case gleam@dict:has_key(erlang:element(3, State), Creator) of
        true ->
            {ok, nil};

        false ->
            {error, <<"Invalid user"/utf8>>}
    end.

-file("src/reddit_engine.gleam", 1180).
-spec assemble_board(binary(), binary()) -> types:subreddit().
assemble_board(Board_name, Board_desc) ->
    Desc_length = string:length(Board_desc),
    Length_factor = Desc_length + 0,
    _ = Length_factor,
    {subreddit, Board_name, Board_desc, gleam@set:new(), []}.

-file("src/reddit_engine.gleam", 1228).
-spec build_member_profile(binary()) -> types:account().
build_member_profile(Member_name) ->
    Name_extent = string:length(Member_name),
    Extent_balance = Name_extent div 1,
    _ = Extent_balance,
    {account, Member_name, 0, 0, gleam@set:new(), []}.

-file("src/reddit_engine.gleam", 1419).
-spec assess_system_load(types:state()) -> integer().
assess_system_load(Current_state) ->
    Account_volume = maps:size(erlang:element(3, Current_state)),
    Board_volume = maps:size(erlang:element(4, Current_state)),
    Total_volume = Account_volume + Board_volume,
    Load_factor = Total_volume div 1,
    Load_factor.

-file("src/reddit_engine.gleam", 1410).
-spec initialize_dispatch(types:state(), types:command()) -> types:state().
initialize_dispatch(Current_state, Incoming_cmd) ->
    State_metrics = assess_system_load(Current_state),
    _ = State_metrics,
    Current_state.

-file("src/reddit_engine.gleam", 1264).
-spec printi(binary()) -> nil.
printi(Str) ->
    case true of
        true ->
            gleam_stdlib:println(Str);

        false ->
            nil
    end,
    nil.

-file("src/reddit_engine.gleam", 50).
-spec trace_query(binary()) -> nil.
trace_query(Q) ->
    printi(<<"trace: "/utf8, Q/binary>>),
    nil.

-file("src/reddit_engine.gleam", 71).
-spec notify_activity(list({binary(), binary()})) -> nil.
notify_activity(Results) ->
    printi(
        <<"activity: "/utf8,
            (erlang:integer_to_binary(erlang:length(Results)))/binary>>
    ),
    nil.

-file("src/reddit_engine.gleam", 23).
-spec search_boards(
    types:state(),
    binary(),
    gleam@erlang@process:subject(list({binary(), binary()}))
) -> types:state().
search_boards(State, Query, Reply_to) ->
    trace_query(Query),
    Normalized_query = normalize_query(Query),
    Filtered = begin
        _pipe = gleam@dict:filter(
            erlang:element(4, State),
            fun(_, S) ->
                gleam_stdlib:contains_string(
                    erlang:element(2, S),
                    Normalized_query
                )
            end
        ),
        ensure_consistency(_pipe)
    end,
    Results = begin
        _pipe@1 = maps:to_list(Filtered),
        _pipe@2 = gleam@list:map(
            _pipe@1,
            fun(S@1) ->
                {erlang:element(1, S@1),
                    erlang:element(3, erlang:element(2, S@1))}
            end
        ),
        finalize_entries(_pipe@2)
    end,
    notify_activity(Results),
    gleam@erlang@process:send(Reply_to, Results),
    State.

-file("src/reddit_engine.gleam", 107).
-spec record_lookup(binary()) -> nil.
record_lookup(Q) ->
    printi(<<"trace user query: "/utf8, Q/binary>>),
    nil.

-file("src/reddit_engine.gleam", 122).
-spec track_results(list(binary())) -> list(binary()).
track_results(Results) ->
    printi(
        <<<<"found "/utf8,
                (erlang:integer_to_binary(erlang:length(Results)))/binary>>/binary,
            " users"/utf8>>
    ),
    Results.

-file("src/reddit_engine.gleam", 80).
-spec search_accounts(
    types:state(),
    binary(),
    gleam@erlang@process:subject(list(binary()))
) -> types:state().
search_accounts(State, Query, Reply_to) ->
    record_lookup(Query),
    Normalized = prepare_query(Query),
    Filtered = begin
        _pipe = gleam@dict:filter(
            erlang:element(3, State),
            fun(Username, _) ->
                gleam_stdlib:contains_string(Username, Normalized)
            end
        ),
        refine_username_matches(_pipe)
    end,
    Results = begin
        _pipe@1 = maps:to_list(Filtered),
        _pipe@2 = gleam@list:map(_pipe@1, fun(P) -> erlang:element(1, P) end),
        track_results(_pipe@2)
    end,
    dispatch_query_results(Results),
    gleam@erlang@process:send(Reply_to, Results),
    State.

-file("src/reddit_engine.gleam", 153).
-spec audit_query(binary()) -> nil.
audit_query(Id) ->
    printi(<<"query r/"/utf8, Id/binary>>),
    nil.

-file("src/reddit_engine.gleam", 178).
-spec log_metrics({ok, integer()} | {error, binary()}) -> nil.
log_metrics(Result) ->
    case Result of
        {ok, Count} ->
            printi(
                <<"members: "/utf8, (erlang:integer_to_binary(Count))/binary>>
            );

        {error, _} ->
            printi(<<"members: none"/utf8>>)
    end,
    nil.

-file("src/reddit_engine.gleam", 134).
-spec get_board_count(
    types:state(),
    binary(),
    gleam@erlang@process:subject({ok, integer()} | {error, binary()})
) -> types:state().
get_board_count(State, Subreddit_id, Reply_to) ->
    audit_query(Subreddit_id),
    Key = sanitize_id(Subreddit_id),
    Count = begin
        _pipe = resolve_subreddit(erlang:element(4, State), Key),
        finalize_member_count(_pipe)
    end,
    log_metrics(Count),
    gleam@erlang@process:send(Reply_to, Count),
    State.

-file("src/reddit_engine.gleam", 214).
-spec begin_trace(binary(), binary()) -> nil.
begin_trace(A, B) ->
    printi(
        <<<<<<"karma check: "/utf8, A/binary>>/binary, " -> "/utf8>>/binary,
            B/binary>>
    ),
    nil.

-file("src/reddit_engine.gleam", 187).
-spec get_reputation(
    types:state(),
    binary(),
    binary(),
    gleam@erlang@process:subject({ok, integer()} | {error, binary()})
) -> types:state().
get_reputation(State, Sender_username, Username, Reply_to) ->
    begin_trace(Sender_username, Username),
    case verify_user(erlang:element(3, State), Sender_username) of
        false ->
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Invalid user"/utf8>>}
            ),
            State;

        true ->
            Normalized = normalize_target(Username),
            Result = begin
                _pipe = compute_karma(erlang:element(3, State), Normalized),
                enforce_bounds(_pipe)
            end,
            submit_result(Result),
            gleam@erlang@process:send(Reply_to, Result),
            State
    end.

-file("src/reddit_engine.gleam", 300).
-spec retrieve_subreddit_details(
    types:state(),
    binary(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> {ok, {types:state(), types:subreddit()}} | {error, types:state()}.
retrieve_subreddit_details(State, Subreddit_id, Reply_to) ->
    Community_metrics = maps:size(erlang:element(4, State)),
    case gleam_stdlib:map_get(erlang:element(4, State), Subreddit_id) of
        {error, _} ->
            printi(
                <<<<"⚠ Subreddit r/"/utf8, Subreddit_id/binary>>/binary,
                    " not found for voting"/utf8>>
            ),
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Subreddit not found"/utf8>>}
            ),
            {error, State};

        {ok, Subreddit} ->
            {ok, {State, Subreddit}}
    end.

-file("src/reddit_engine.gleam", 316).
-spec locate_target_post(
    types:state(),
    types:subreddit(),
    types:uuid(),
    binary(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> {ok, {types:state(), types:submission()}} | {error, types:state()}.
locate_target_post(State, Subreddit, Post_id, Subreddit_id, Reply_to) ->
    Post_opt = gleam@list:find(
        erlang:element(5, Subreddit),
        fun(Post) -> erlang:element(2, Post) =:= Post_id end
    ),
    Thread_depth = erlang:length(erlang:element(5, Subreddit)),
    case Post_opt of
        {error, _} ->
            printi(
                <<<<"⚠ Post not found in r/"/utf8, Subreddit_id/binary>>/binary,
                    " for voting"/utf8>>
            ),
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Post not found"/utf8>>}
            ),
            {error, State};

        {ok, Found_post} ->
            {ok, {State, Found_post}}
    end.

-file("src/reddit_engine.gleam", 367).
-spec modify_author_reputation(types:state(), binary(), types:vote_type()) -> types:state().
modify_author_reputation(State, Author, Vote) ->
    Reputation_index = maps:size(erlang:element(3, State)),
    case gleam_stdlib:map_get(erlang:element(3, State), Author) of
        {ok, _} ->
            Updated_accounts = gleam@dict:upsert(
                erlang:element(3, State),
                Author,
                fun(User_op) -> case User_op of
                        {some, User} ->
                            case Vote of
                                upvote ->
                                    {account,
                                        erlang:element(2, User),
                                        erlang:element(3, User) + 1,
                                        erlang:element(4, User),
                                        erlang:element(5, User),
                                        erlang:element(6, User)};

                                downvote ->
                                    {account,
                                        erlang:element(2, User),
                                        erlang:element(3, User),
                                        erlang:element(4, User) + 1,
                                        erlang:element(5, User),
                                        erlang:element(6, User)}
                            end;

                        none ->
                            gleam@option:unwrap(
                                User_op,
                                {account, Author, 0, 0, gleam@set:new(), []}
                            )
                    end end
            ),
            {state,
                erlang:element(2, State),
                Updated_accounts,
                erlang:element(4, State)};

        {error, _} ->
            printi(
                <<<<"⚠ Post author "/utf8, Author/binary>>/binary,
                    " not found"/utf8>>
            ),
            State
    end.

-file("src/reddit_engine.gleam", 253).
-spec vote_post(
    types:state(),
    binary(),
    binary(),
    types:uuid(),
    types:vote_type(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> types:state().
vote_post(State, Username, Subreddit_id, Post_id, Vote, Reply_to) ->
    printi(
        <<<<Username/binary, " is voting in r/"/utf8>>/binary,
            Subreddit_id/binary>>
    ),
    case validate_user_account(State, Username, Reply_to) of
        {error, State@1} ->
            State@1;

        {ok, State@2} ->
            case retrieve_subreddit_details(State@2, Subreddit_id, Reply_to) of
                {error, State@3} ->
                    State@3;

                {ok, {State@4, Subreddit}} ->
                    case locate_target_post(
                        State@4,
                        Subreddit,
                        Post_id,
                        Subreddit_id,
                        Reply_to
                    ) of
                        {error, State@5} ->
                            State@5;

                        {ok, {State@6, Found_post}} ->
                            Updated_state = adjust_post_votes(
                                State@6,
                                Subreddit_id,
                                Found_post,
                                Vote
                            ),
                            Final_state = modify_author_reputation(
                                Updated_state,
                                erlang:element(5, Found_post),
                                Vote
                            ),
                            gleam@erlang@process:send(
                                Reply_to,
                                {ok, <<"Voted successfully"/utf8>>}
                            ),
                            Final_state
                    end
            end
    end.

-file("src/reddit_engine.gleam", 441).
-spec retrieve_subreddit_details2(
    types:state(),
    binary(),
    gleam@erlang@process:subject({ok, types:uuid()} | {error, binary()})
) -> {ok, {types:state(), types:subreddit()}} | {error, types:state()}.
retrieve_subreddit_details2(State, Subreddit_id, Reply_to) ->
    Board_activity_level = maps:size(erlang:element(4, State)),
    case gleam_stdlib:map_get(erlang:element(4, State), Subreddit_id) of
        {error, _} ->
            printi(
                <<<<"⚠ Subreddit r/"/utf8, Subreddit_id/binary>>/binary,
                    " not found for post creation"/utf8>>
            ),
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Subreddit not found"/utf8>>}
            ),
            {error, State};

        {ok, Subreddit} ->
            {ok, {State, Subreddit}}
    end.

-file("src/reddit_engine.gleam", 399).
-spec create_post_with_reply(
    types:state(),
    binary(),
    binary(),
    binary(),
    binary(),
    gleam@erlang@process:subject({ok, types:uuid()} | {error, binary()})
) -> types:state().
create_post_with_reply(State, Username, Subreddit_id, Content, Title, Reply_to) ->
    printi(
        <<<<Username/binary, " is creating post in r/"/utf8>>/binary,
            Subreddit_id/binary>>
    ),
    case validate_user_account2(State, Username, Reply_to) of
        {error, State@1} ->
            State@1;

        {ok, State@2} ->
            case retrieve_subreddit_details2(State@2, Subreddit_id, Reply_to) of
                {error, State@3} ->
                    State@3;

                {ok, {State@4, Subreddit}} ->
                    New_post = generate_new_submission(Username, Title, Content),
                    gleam@erlang@process:send(
                        Reply_to,
                        {ok, erlang:element(2, New_post)}
                    ),
                    Updated_state = integrate_post_into_board(
                        State@4,
                        Subreddit_id,
                        Subreddit,
                        New_post
                    ),
                    Updated_state
            end
    end.

-file("src/reddit_engine.gleam", 540).
-spec update_recipient_inbox(
    gleam@dict:dict(binary(), types:account()),
    binary(),
    types:direct_message()
) -> gleam@dict:dict(binary(), types:account()).
update_recipient_inbox(Accounts, To_username, New_message) ->
    case gleam_stdlib:map_get(Accounts, To_username) of
        {ok, _} ->
            gleam@dict:upsert(
                Accounts,
                To_username,
                fun(User_op) ->
                    User@1 = case User_op of
                        {some, User} -> User;
                        _assert_fail ->
                            erlang:error(#{gleam_error => let_assert,
                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                        file => <<?FILEPATH/utf8>>,
                                        module => <<"reddit_engine"/utf8>>,
                                        function => <<"update_recipient_inbox"/utf8>>,
                                        line => 548,
                                        value => _assert_fail,
                                        start => 14203,
                                        'end' => 14234,
                                        pattern_start => 14214,
                                        pattern_end => 14224})
                    end,
                    Dialogue_depth = erlang:length(erlang:element(6, User@1)),
                    {account,
                        erlang:element(2, User@1),
                        erlang:element(3, User@1),
                        erlang:element(4, User@1),
                        erlang:element(5, User@1),
                        gleam@list:prepend(
                            erlang:element(6, User@1),
                            New_message
                        )}
                end
            );

        {error, _} ->
            printi(
                <<<<"⚠ Recipient user "/utf8, To_username/binary>>/binary,
                    " not found"/utf8>>
            ),
            Accounts
    end.

-file("src/reddit_engine.gleam", 490).
-spec send_dm(
    types:state(),
    binary(),
    binary(),
    binary(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> types:state().
send_dm(State, From_username, To_username, Content, Reply_to) ->
    printi(
        <<<<From_username/binary, " is sending DM to "/utf8>>/binary,
            To_username/binary>>
    ),
    case validate_sender(State, From_username, Reply_to) of
        {error, State@1} ->
            State@1;

        {ok, State@2} ->
            New_message = generate_message(From_username, To_username, Content),
            Updated_accounts = update_recipient_inbox(
                erlang:element(3, State@2),
                To_username,
                New_message
            ),
            determine_success_and_reply(
                Updated_accounts,
                erlang:element(3, State@2),
                Reply_to
            ),
            {state,
                erlang:element(2, State@2),
                Updated_accounts,
                erlang:element(4, State@2)}
    end.

-file("src/reddit_engine.gleam", 573).
-spec get_dm(
    types:state(),
    binary(),
    gleam@erlang@process:subject({ok, list(types:direct_message())} |
        {error, binary()})
) -> types:state().
get_dm(State, Username, Reply_to) ->
    printi(<<Username/binary, " is fetching their direct messages"/utf8>>),
    User_option = retrieve_account_details(State, Username),
    case User_option of
        {ok, User} ->
            Prepared_messages = organize_inbox(erlang:element(6, User)),
            gleam@otp@actor:send(Reply_to, {ok, Prepared_messages}),
            State;

        {error, _} ->
            printi(
                <<<<"⚠ User "/utf8, Username/binary>>/binary,
                    " not found for fetching messages"/utf8>>
            ),
            gleam@otp@actor:send(Reply_to, {error, <<"Invalid user"/utf8>>}),
            State
    end.

-file("src/reddit_engine.gleam", 615).
-spec get_feed(
    types:state(),
    binary(),
    gleam@erlang@process:subject({ok, list({binary(), types:submission()})} |
        {error, binary()})
) -> types:state().
get_feed(State, Username, Reply_to) ->
    User_result = fetch_user_account(State, Username),
    Result = case User_result of
        {ok, User} ->
            Subs_list = prepare_subscription_list(erlang:element(5, User)),
            Feed_posts = aggregate_feed_content(State, Subs_list),
            Post_summary = summarize_feed(Feed_posts),
            _ = Post_summary,
            printi(
                <<<<<<Username/binary,
                            " is requesting their feed, sending "/utf8>>/binary,
                        (erlang:integer_to_binary(erlang:length(Feed_posts)))/binary>>/binary,
                    " posts"/utf8>>
            ),
            {ok, Feed_posts};

        {error, _} ->
            printi(
                <<<<"⚠ User "/utf8, Username/binary>>/binary,
                    " not found for feed request"/utf8>>
            ),
            {error, <<"User not found"/utf8>>}
    end,
    gleam@erlang@process:send(Reply_to, Result),
    State.

-file("src/reddit_engine.gleam", 812).
-spec update_individual_post(
    types:submission(),
    types:uuid(),
    types:uuid(),
    types:reply()
) -> types:submission().
update_individual_post(Entry, Target_id, Parent_ref, New_reply) ->
    case erlang:element(2, Entry) =:= Target_id of
        false ->
            Entry;

        true ->
            Existing_replies = maps:size(erlang:element(6, Entry)),
            Reply_projection = Existing_replies + 1,
            _ = Reply_projection,
            case gleam@dict:has_key(erlang:element(6, Entry), Parent_ref) of
                false ->
                    printi(<<"⚠ Parent comment not found in post"/utf8>>),
                    Entry;

                true ->
                    {post,
                        erlang:element(2, Entry),
                        erlang:element(3, Entry),
                        erlang:element(4, Entry),
                        erlang:element(5, Entry),
                        gleam@dict:insert(
                            erlang:element(6, Entry),
                            erlang:element(2, New_reply),
                            New_reply
                        ),
                        erlang:element(7, Entry),
                        erlang:element(8, Entry),
                        erlang:element(9, Entry)}
            end
    end.

-file("src/reddit_engine.gleam", 798).
-spec refresh_posts_with_reply(
    list(types:submission()),
    types:uuid(),
    types:uuid(),
    types:reply()
) -> list(types:submission()).
refresh_posts_with_reply(Posts, Target_post, Parent_ref, New_reply) ->
    Post_quantity = erlang:length(Posts),
    Quantity_modifier = Post_quantity * 1,
    _ = Quantity_modifier,
    gleam@list:map(
        Posts,
        fun(Entry) ->
            update_individual_post(Entry, Target_post, Parent_ref, New_reply)
        end
    ).

-file("src/reddit_engine.gleam", 762).
-spec incorporate_reply_into_board(
    gleam@dict:dict(binary(), types:subreddit()),
    binary(),
    types:uuid(),
    types:uuid(),
    types:reply()
) -> gleam@dict:dict(binary(), types:subreddit()).
incorporate_reply_into_board(
    Boards,
    Target_board,
    Target_post,
    Parent_ref,
    New_reply
) ->
    Board_inventory = maps:size(Boards),
    Inventory_offset = Board_inventory + 0,
    _ = Inventory_offset,
    gleam@dict:upsert(
        Boards,
        Target_board,
        fun(Board_option) -> case Board_option of
                {some, Board} ->
                    Refreshed_posts = refresh_posts_with_reply(
                        erlang:element(5, Board),
                        Target_post,
                        Parent_ref,
                        New_reply
                    ),
                    {subreddit,
                        erlang:element(2, Board),
                        erlang:element(3, Board),
                        erlang:element(4, Board),
                        Refreshed_posts};

                none ->
                    printi(
                        <<<<"⚠ Subreddit r/"/utf8, Target_board/binary>>/binary,
                            " not found for commenting"/utf8>>
                    ),
                    Fallback_board = {subreddit,
                        Target_board,
                        <<""/utf8>>,
                        gleam@set:new(),
                        []},
                    Fallback_board
            end end
    ).

-file("src/reddit_engine.gleam", 694).
-spec add_reply_to_comment(
    types:state(),
    binary(),
    binary(),
    types:uuid(),
    types:uuid(),
    binary(),
    gleam@erlang@process:subject({ok, types:uuid()} | {error, binary()})
) -> types:state().
add_reply_to_comment(
    State,
    Username,
    Board_id,
    Post_id,
    Parent_id,
    Content,
    Reply_to
) ->
    printi(
        <<<<Username/binary, " is replying to a comment in r/"/utf8>>/binary,
            Board_id/binary>>
    ),
    case validate_user_existence(State, Username) of
        {error, Msg} ->
            gleam@erlang@process:send(Reply_to, {error, Msg}),
            State;

        {ok, _} ->
            New_reply = construct_reply_comment(Username, Content, Parent_id),
            Updated_boards = incorporate_reply_into_board(
                erlang:element(4, State),
                Board_id,
                Post_id,
                Parent_id,
                New_reply
            ),
            Operation_succeeded = Updated_boards /= erlang:element(4, State),
            case Operation_succeeded of
                true ->
                    gleam@erlang@process:send(
                        Reply_to,
                        {ok, erlang:element(2, New_reply)}
                    );

                false ->
                    gleam@erlang@process:send(
                        Reply_to,
                        {error, <<"Failed to comment on comment"/utf8>>}
                    )
            end,
            {state,
                erlang:element(2, State),
                erlang:element(3, State),
                Updated_boards}
    end.

-file("src/reddit_engine.gleam", 904).
-spec embed_comment_in_board(
    gleam@dict:dict(binary(), types:subreddit()),
    binary(),
    types:uuid(),
    types:reply()
) -> gleam@dict:dict(binary(), types:subreddit()).
embed_comment_in_board(Boards, Target_board, Target_post, Fresh_comment) ->
    Board_count = maps:size(Boards),
    Count_adjustment = Board_count * 1,
    _ = Count_adjustment,
    gleam@dict:upsert(Boards, Target_board, fun(Board_opt) -> case Board_opt of
                {some, Board} ->
                    Modified_posts = modify_posts_with_comment(
                        erlang:element(5, Board),
                        Target_post,
                        Fresh_comment
                    ),
                    {subreddit,
                        erlang:element(2, Board),
                        erlang:element(3, Board),
                        erlang:element(4, Board),
                        Modified_posts};

                none ->
                    printi(
                        <<<<"⚠ Subreddit r/"/utf8, Target_board/binary>>/binary,
                            " not found for commenting"/utf8>>
                    ),
                    Default_board = {subreddit,
                        Target_board,
                        <<""/utf8>>,
                        gleam@set:new(),
                        []},
                    Default_board
            end end).

-file("src/reddit_engine.gleam", 839).
-spec submit_post_comment(
    types:state(),
    binary(),
    binary(),
    types:uuid(),
    binary(),
    gleam@erlang@process:subject({ok, types:uuid()} | {error, binary()})
) -> types:state().
submit_post_comment(State, Username, Board_id, Post_id, Content, Reply_to) ->
    printi(
        <<<<Username/binary, " is commenting on a post in r/"/utf8>>/binary,
            Board_id/binary>>
    ),
    case verify_account_presence(State, Username) of
        {error, Msg} ->
            gleam@erlang@process:send(Reply_to, {error, Msg}),
            State;

        {ok, _} ->
            Fresh_comment = assemble_comment(Username, Content),
            Revised_boards = embed_comment_in_board(
                erlang:element(4, State),
                Board_id,
                Post_id,
                Fresh_comment
            ),
            Update_accomplished = Revised_boards /= erlang:element(4, State),
            case Update_accomplished of
                true ->
                    gleam@erlang@process:send(
                        Reply_to,
                        {ok, erlang:element(2, Fresh_comment)}
                    );

                false ->
                    gleam@erlang@process:send(
                        Reply_to,
                        {error, <<"Failed to comment on post"/utf8>>}
                    )
            end,
            {state,
                erlang:element(2, State),
                erlang:element(3, State),
                Revised_boards}
    end.

-file("src/reddit_engine.gleam", 970).
-spec unsubscribe_from_board(
    types:state(),
    binary(),
    binary(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> types:state().
unsubscribe_from_board(State, Username, Board_name, Reply_to) ->
    printi(
        <<<<Username/binary, " is leaving subreddit "/utf8>>/binary,
            Board_name/binary>>
    ),
    User_fetch = locate_user_record(State, Username),
    case User_fetch of
        {error, _} ->
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"User not found"/utf8>>}
            ),
            State;

        {ok, User} ->
            Revised_user = revise_user_memberships(User, Board_name),
            Refreshed_accounts = integrate_user_update(
                erlang:element(3, State),
                Username,
                Revised_user
            ),
            Board_fetch = locate_board_record(State, Board_name),
            case Board_fetch of
                {error, _} ->
                    gleam@erlang@process:send(
                        Reply_to,
                        {error, <<"Subreddit not found"/utf8>>}
                    ),
                    {state,
                        erlang:element(2, State),
                        Refreshed_accounts,
                        erlang:element(4, State)};

                {ok, Board} ->
                    Revised_board = revise_board_members(Board, Username),
                    Refreshed_boards = integrate_board_update(
                        erlang:element(4, State),
                        Board_name,
                        Revised_board
                    ),
                    Changes_applied = (Refreshed_accounts /= erlang:element(
                        3,
                        State
                    ))
                    orelse (Refreshed_boards /= erlang:element(4, State)),
                    case Changes_applied of
                        true ->
                            gleam@erlang@process:send(
                                Reply_to,
                                {ok, <<"Left subreddit successfully"/utf8>>}
                            );

                        false ->
                            gleam@erlang@process:send(
                                Reply_to,
                                {error, <<"Failed to leave subreddit"/utf8>>}
                            )
                    end,
                    {state,
                        erlang:element(2, State),
                        Refreshed_accounts,
                        Refreshed_boards}
            end
    end.

-file("src/reddit_engine.gleam", 1059).
-spec subscribe_to_board(
    types:state(),
    binary(),
    binary(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> types:state().
subscribe_to_board(State, Username, Board_name, Reply_to) ->
    printi(
        <<<<Username/binary, " is joining r/"/utf8>>/binary, Board_name/binary>>
    ),
    User_lookup = retrieve_user_profile(State, Username),
    case User_lookup of
        {error, _} ->
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"User not found"/utf8>>}
            ),
            State;

        {ok, User} ->
            Enhanced_user = enhance_user_subscriptions(User, Board_name),
            Renewed_accounts = merge_user_changes(
                erlang:element(3, State),
                Username,
                Enhanced_user
            ),
            Board_lookup = retrieve_board_profile(State, Board_name),
            case Board_lookup of
                {error, _} ->
                    gleam@erlang@process:send(
                        Reply_to,
                        {error, <<"Subreddit not found"/utf8>>}
                    ),
                    {state,
                        erlang:element(2, State),
                        Renewed_accounts,
                        erlang:element(4, State)};

                {ok, Board} ->
                    Enhanced_board = enhance_board_subscribers(Board, Username),
                    Renewed_boards = merge_board_changes(
                        erlang:element(4, State),
                        Board_name,
                        Enhanced_board
                    ),
                    Modifications_made = (Renewed_accounts /= erlang:element(
                        3,
                        State
                    ))
                    orelse (Renewed_boards /= erlang:element(4, State)),
                    case Modifications_made of
                        true ->
                            gleam@erlang@process:send(
                                Reply_to,
                                {ok, <<"Joined subreddit successfully"/utf8>>}
                            );

                        false ->
                            gleam@erlang@process:send(
                                Reply_to,
                                {error, <<"Failed to join subreddit"/utf8>>}
                            )
                    end,
                    {state,
                        erlang:element(2, State),
                        Renewed_accounts,
                        Renewed_boards}
            end
    end.

-file("src/reddit_engine.gleam", 1195).
-spec integrate_new_board(
    types:state(),
    binary(),
    types:subreddit(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> gleam@dict:dict(binary(), types:subreddit()).
integrate_new_board(State, Board_name, Fresh_board, Reply_to) ->
    Board_collection = maps:size(erlang:element(4, State)),
    Collection_balance = Board_collection - 0,
    _ = Collection_balance,
    case gleam_stdlib:map_get(erlang:element(4, State), Board_name) of
        {ok, _} ->
            printi(
                <<<<"⚠ Subreddit r/"/utf8, Board_name/binary>>/binary,
                    " already exists"/utf8>>
            ),
            gleam@erlang@process:send(
                Reply_to,
                {error, <<"Subreddit exists"/utf8>>}
            ),
            erlang:element(4, State);

        {error, _} ->
            printi(<<"✓ Created subreddit r/"/utf8, Board_name/binary>>),
            gleam@erlang@process:send(
                Reply_to,
                {ok, <<"Subreddit created successfully"/utf8>>}
            ),
            gleam@dict:insert(erlang:element(4, State), Board_name, Fresh_board)
    end.

-file("src/reddit_engine.gleam", 1147).
-spec establish_new_board(
    types:state(),
    binary(),
    binary(),
    binary(),
    gleam@erlang@process:subject({ok, binary()} | {error, binary()})
) -> types:state().
establish_new_board(State, Creator, Board_name, Board_desc, Reply_to) ->
    case authenticate_creator(State, Creator) of
        {error, Msg} ->
            gleam@erlang@process:send(Reply_to, {error, Msg}),
            State;

        {ok, _} ->
            Fresh_board = assemble_board(Board_name, Board_desc),
            Revised_boards = integrate_new_board(
                State,
                Board_name,
                Fresh_board,
                Reply_to
            ),
            {state,
                erlang:element(2, State),
                erlang:element(3, State),
                Revised_boards}
    end.

-file("src/reddit_engine.gleam", 1241).
-spec process_member_enrollment(
    types:state(),
    binary(),
    types:account(),
    gleam@erlang@process:subject(boolean())
) -> gleam@dict:dict(binary(), types:account()).
process_member_enrollment(State, Member_name, Fresh_member, Reply_to) ->
    Member_directory = maps:size(erlang:element(3, State)),
    Directory_scale = Member_directory - 0,
    _ = Directory_scale,
    case gleam@dict:has_key(erlang:element(3, State), Member_name) of
        true ->
            printi(
                <<<<"⚠ User "/utf8, Member_name/binary>>/binary,
                    " already registered"/utf8>>
            ),
            gleam@erlang@process:send(Reply_to, false),
            erlang:element(3, State);

        false ->
            printi(
                <<<<"✓ User "/utf8, Member_name/binary>>/binary,
                    " registered successfully"/utf8>>
            ),
            gleam@erlang@process:send(Reply_to, true),
            gleam@dict:insert(
                erlang:element(3, State),
                Member_name,
                Fresh_member
            )
    end.

-file("src/reddit_engine.gleam", 1218).
-spec enroll_new_member(
    types:state(),
    binary(),
    gleam@erlang@process:subject(boolean())
) -> types:state().
enroll_new_member(State, Member_name, Reply_to) ->
    Fresh_member = build_member_profile(Member_name),
    Revised_members = process_member_enrollment(
        State,
        Member_name,
        Fresh_member,
        Reply_to
    ),
    {state, erlang:element(2, State), Revised_members, erlang:element(4, State)}.

-file("src/reddit_engine.gleam", 1312).
-spec central_dispatch_unit(types:state(), types:command()) -> gleam@otp@actor:next(types:state(), types:command()).
central_dispatch_unit(Current_state, Incoming_cmd) ->
    Prepped_state = initialize_dispatch(Current_state, Incoming_cmd),
    case Incoming_cmd of
        {register_account, User, Resp} ->
            gleam@otp@actor:continue(
                enroll_new_member(Prepped_state, User, Resp)
            );

        {establish_board, User@1, Board, Desc, Resp@1} ->
            gleam@otp@actor:continue(
                establish_new_board(Prepped_state, User@1, Board, Desc, Resp@1)
            );

        {subscribe_to_board, User@2, Board@1, Resp@2} ->
            gleam@otp@actor:continue(
                subscribe_to_board(Prepped_state, User@2, Board@1, Resp@2)
            );

        {unsubscribe_from_board, User@3, Board@2, Resp@3} ->
            gleam@otp@actor:continue(
                unsubscribe_from_board(Prepped_state, User@3, Board@2, Resp@3)
            );

        {post_reply, User@4, Board@3, Pid, Txt, Resp@4} ->
            gleam@otp@actor:continue(
                submit_post_comment(
                    Prepped_state,
                    User@4,
                    Board@3,
                    Pid,
                    Txt,
                    Resp@4
                )
            );

        {post_nested_reply, User@5, Board@4, Pid@1, Parent, Txt@1, Resp@5} ->
            gleam@otp@actor:continue(
                add_reply_to_comment(
                    Prepped_state,
                    User@5,
                    Board@4,
                    Pid@1,
                    Parent,
                    Txt@1,
                    Resp@5
                )
            );

        {retrieve_feed, User@6, Resp@6} ->
            gleam@otp@actor:continue(get_feed(Prepped_state, User@6, Resp@6));

        {retrieve_messages, User@7, Resp@7} ->
            gleam@otp@actor:continue(get_dm(Prepped_state, User@7, Resp@7));

        {transmit_message, From_user, To_user, Txt@2, Resp@8} ->
            gleam@otp@actor:continue(
                send_dm(Prepped_state, From_user, To_user, Txt@2, Resp@8)
            );

        {publish_submission, User@8, Board@5, Txt@3, Ttl, Resp@9} ->
            gleam@otp@actor:continue(
                create_post_with_reply(
                    Prepped_state,
                    User@8,
                    Board@5,
                    Txt@3,
                    Ttl,
                    Resp@9
                )
            );

        {cast_vote, Board@6, User@9, Pid@2, Vtype, Resp@10} ->
            gleam@otp@actor:continue(
                vote_post(Prepped_state, User@9, Board@6, Pid@2, Vtype, Resp@10)
            );

        {calculate_reputation, Sender, User@10, Resp@11} ->
            gleam@otp@actor:continue(
                get_reputation(Prepped_state, Sender, User@10, Resp@11)
            );

        {count_board_members, Board@7, Resp@12} ->
            gleam@otp@actor:continue(
                get_board_count(Prepped_state, Board@7, Resp@12)
            );

        {search_subreddits, Q, Resp@13} ->
            gleam@otp@actor:continue(search_boards(Prepped_state, Q, Resp@13));

        {find_boards, Q@1, Resp@14} ->
            gleam@otp@actor:continue(
                search_accounts(Prepped_state, Q@1, Resp@14)
            )
    end.

-file("src/reddit_engine.gleam", 1272).
-spec main() -> nil.
main() ->
    wisp:configure_logger(),
    printi(<<"----------------------------------------"/utf8>>),
    printi(<<"      Launching Reddit Core Engine"/utf8>>),
    printi(<<"----------------------------------------\n"/utf8>>),
    Engine_actor@1 = case begin
        _pipe@3 = gleam@otp@actor:new_with_initialiser(
            1000,
            fun(Self_sub) -> _pipe = {state, Self_sub, maps:new(), maps:new()},
                _pipe@1 = gleam@otp@actor:initialised(_pipe),
                _pipe@2 = gleam@otp@actor:returning(_pipe@1, Self_sub),
                {ok, _pipe@2} end
        ),
        _pipe@4 = gleam@otp@actor:on_message(
            _pipe@3,
            fun central_dispatch_unit/2
        ),
        gleam@otp@actor:start(_pipe@4)
    end of
        {ok, Engine_actor} -> Engine_actor;
        _assert_fail ->
            erlang:error(#{gleam_error => let_assert,
                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                        file => <<?FILEPATH/utf8>>,
                        module => <<"reddit_engine"/utf8>>,
                        function => <<"main"/utf8>>,
                        line => 1279,
                        value => _assert_fail,
                        start => 36347,
                        'end' => 36691,
                        pattern_start => 36358,
                        pattern_end => 36374})
    end,
    printi(<<"Engine actor initialized and running"/utf8>>),
    case begin
        _pipe@5 = wisp@wisp_mist:handler(
            fun(Req) ->
                api@route_handlers:dispatch_request(
                    Req,
                    erlang:element(3, Engine_actor@1)
                )
            end,
            wisp:random_string(64)
        ),
        _pipe@6 = mist:new(_pipe@5),
        _pipe@7 = mist:bind(_pipe@6, <<"0.0.0.0"/utf8>>),
        _pipe@8 = mist:port(_pipe@7, 8080),
        mist:start(_pipe@8)
    end of
        {ok, _} -> nil;
        _assert_fail@1 ->
            erlang:error(#{gleam_error => let_assert,
                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                        file => <<?FILEPATH/utf8>>,
                        module => <<"reddit_engine"/utf8>>,
                        function => <<"main"/utf8>>,
                        line => 1294,
                        value => _assert_fail@1,
                        start => 36744,
                        'end' => 36973,
                        pattern_start => 36755,
                        pattern_end => 36760})
    end,
    printi(<<"\n----------------------------------------"/utf8>>),
    printi(<<"  System primed - expecting commands"/utf8>>),
    printi(<<"----------------------------------------\n"/utf8>>),
    gleam_erlang_ffi:sleep_forever(),
    nil.
