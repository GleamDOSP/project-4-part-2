-record(retrieve_feed, {
    username :: binary(),
    reply_to :: gleam@erlang@process:subject({ok,
            list({binary(), types:submission()})} |
        {error, binary()})
}).
