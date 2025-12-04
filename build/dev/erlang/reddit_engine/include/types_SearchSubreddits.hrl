-record(search_subreddits, {
    'query' :: binary(),
    reply_to :: gleam@erlang@process:subject(list({binary(), binary()}))
}).
