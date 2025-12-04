-record(retrieve_messages, {
    username :: binary(),
    reply_to :: gleam@erlang@process:subject({ok, list(types:direct_message())} |
        {error, binary()})
}).
