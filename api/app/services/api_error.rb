# Error con formato único de la API: { error: { code, message, details } }
class ApiError < StandardError
  attr_reader :code, :status, :details

  def initialize(code, message, status:, details: {})
    super(message)
    @code, @status, @details = code, status, details
  end

  def self.invalid_transition(msg = "Esta acción no está permitida en el estado actual del gasto.") = new("invalid_transition", msg, status: :conflict)
  def self.stale(msg = "Este gasto ya fue decidido por otra persona. Recarga para ver el estado actual.") = new("stale_record", msg, status: :conflict)
  def self.forbidden(msg = "No tienes permiso para hacer esto.") = new("forbidden", msg, status: :forbidden)
  def self.invalid(msg, code: "validation_failed", details: {}) = new(code, msg, status: :unprocessable_entity, details: details)
end
