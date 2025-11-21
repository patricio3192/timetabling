from ortools.sat.python import cp_model

model = cp_model.CpModel()

# Variables
x = model.NewBoolVar("x")
y = model.NewBoolVar("y")
z = model.NewBoolVar("z")

# Restricciones: no se puede activar más de una
model.Add(x + y + z <= 1)

# Objetivo: activar una, si se puede
model.Maximize(x + y + z)

solver = cp_model.CpSolver()
result = solver.Solve(model)

print("Status:", solver.StatusName(result))
print("x:", solver.Value(x))
print("y:", solver.Value(y))
print("z:", solver.Value(z))
