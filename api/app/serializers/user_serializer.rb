class UserSerializer
  def self.call(u) = { id: u.id, name: u.name, email: u.email, role: u.role, manager_id: u.manager_id }
end
