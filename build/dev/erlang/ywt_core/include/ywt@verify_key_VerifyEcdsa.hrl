-record(verify_ecdsa, {
    id :: gleam@option:option(binary()),
    curve :: ywt@internal@core:named_curve(),
    digest_type :: ywt@internal@core:digest_type(),
    public_key :: bitstring()
}).
