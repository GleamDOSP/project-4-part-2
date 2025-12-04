-record(find_boards, {
    'query' :: binary(),
    reply_to :: gleam@erlang@process:subject(list(binary()))
}).
