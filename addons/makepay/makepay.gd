extends Node

signal payment_link_created(payment_link: Dictionary)
signal payment_failed(message: String)

var backend_url := ""
var _request: HTTPRequest

func _ready() -> void:
    _request = HTTPRequest.new()
    _request.name = "MakePayHTTPRequest"
    add_child(_request)
    _request.request_completed.connect(_on_request_completed)

func configure(base_url: String) -> void:
    backend_url = base_url.strip_edges().trim_suffix("/")

func create_payment_link(payload: Dictionary) -> void:
    if backend_url.is_empty():
        payment_failed.emit("MakePay backend URL is not configured.")
        return

    var body := JSON.stringify(payload)
    var headers := PackedStringArray(["Content-Type: application/json", "Accept: application/json"])
    var error := _request.request(
        "%s/api/makepay/payment-links" % backend_url,
        headers,
        HTTPClient.METHOD_POST,
        body
    )

    if error != OK:
        payment_failed.emit("Could not start MakePay payment request: %s" % error_string(error))

func open_checkout(checkout_url: String) -> void:
    if checkout_url.strip_edges().is_empty():
        payment_failed.emit("MakePay checkout URL is empty.")
        return

    var error := OS.shell_open(checkout_url)
    if error != OK:
        payment_failed.emit("Could not open MakePay checkout: %s" % error_string(error))

func _on_request_completed(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    var text := body.get_string_from_utf8()
    var parser := JSON.new()
    var parse_error := parser.parse(text)

    if parse_error != OK:
        payment_failed.emit("MakePay backend returned invalid JSON.")
        return

    var data = parser.data
    if response_code < 200 or response_code >= 300:
        if typeof(data) == TYPE_DICTIONARY and data.has("error"):
            payment_failed.emit(str(data["error"]))
        else:
            payment_failed.emit("MakePay backend request failed with HTTP %s." % response_code)
        return

    if typeof(data) != TYPE_DICTIONARY:
        payment_failed.emit("MakePay backend response was not an object.")
        return

    payment_link_created.emit(data)

