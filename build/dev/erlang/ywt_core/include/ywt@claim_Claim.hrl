-record(claim, {
    name :: binary(),
    is_required :: boolean(),
    verify :: fun((gleam@dynamic:dynamic_()) -> {ok, nil} |
        {error, ywt@internal@core:parse_error()}),
    value :: fun(() -> gleam@json:json())
}).
