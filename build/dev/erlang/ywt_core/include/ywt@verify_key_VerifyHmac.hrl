-record(verify_hmac, {
    id :: gleam@option:option(binary()),
    digest_type :: ywt@internal@core:digest_type(),
    secret :: bitstring()
}).
