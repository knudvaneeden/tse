import Lean

/-
  Filename: mathproduct2integers5atend.lean
  Version: 1.0.0.0.2
  Date: 2026-12-15
  TSE / COMLEAN.BAT
  Standalone Lean 4: no Mathlib or Lake project required.
-/

theorem square_ending_in_5 (n : Int) :
    (10 * n + 5)^2 = 100 * n * (n + 1) + 25 := by
  calc
    (10 * n + 5)^2 = (10 * n + 5) * (10 * n + 5) := by grind
    _ = 100 * n^2 + 50 * n + 50 * n + 25 := by grind
    _ = 100 * n^2 + 100 * n + 25 := by grind
    _ = 100 * n * (n + 1) + 25 := by grind

theorem last_two_digits (n : Int) :
    (10 * n + 5)^2 % 100 = 25 := by
  rw [square_ending_in_5]
  have h : 100 * n * (n + 1) + 25 =
      100 * (n * (n + 1)) + 25 := by grind
  rw [h]
  omega

theorem consecutive_product_even (n : Int) :
    n * (n + 1) % 2 = 0 := by
  by_cases h : n % 2 = 0
  . have hk : n = 2 * (n / 2) := by omega
    have hp : n * (n + 1) = 2 * ((n / 2) * (n + 1)) := by
      calc
        n * (n + 1) = (2 * (n / 2)) * (n + 1) :=
          congrArg (fun x : Int => x * (n + 1)) hk
        _ = 2 * ((n / 2) * (n + 1)) := by grind
    rw [hp]
    omega
  . have hk : n + 1 = 2 * ((n + 1) / 2) := by omega
    have hp : n * (n + 1) = 2 * (n * ((n + 1) / 2)) := by
      calc
        n * (n + 1) = n * (2 * ((n + 1) / 2)) :=
          congrArg (fun x : Int => n * x) hk
        _ = 2 * (n * ((n + 1) / 2)) := by grind
    rw [hp]
    omega

theorem square_modulo_200 (n : Int) :
    (10 * n + 5)^2 % 200 = 25 := by
  have he := consecutive_product_even n
  have hk : n * (n + 1) = 2 * ((n * (n + 1)) / 2) := by omega
  rw [square_ending_in_5]
  have hp : 100 * n * (n + 1) + 25 =
      200 * ((n * (n + 1)) / 2) + 25 := by
    calc
      100 * n * (n + 1) + 25 = 100 * (n * (n + 1)) + 25 := by grind
      _ = 100 * (2 * ((n * (n + 1)) / 2)) + 25 :=
        congrArg (fun x : Int => 100 * x + 25) hk
      _ = 200 * ((n * (n + 1)) / 2) + 25 := by grind
  rw [hp]
  omega

theorem any_integer_ending_in_5 (x : Int) (h : x % 10 = 5) :
    x^2 % 100 = 25 := by
  have hx : x = 10 * (x / 10) + 5 := by omega
  calc
    x^2 % 100 = (10 * (x / 10) + 5)^2 % 100 :=
      congrArg (fun y : Int => y^2 % 100) hx
    _ = 25 := last_two_digits (x / 10)

example : (5 : Int)^2 = 25 := by decide
example : (15 : Int)^2 = 225 := by decide
example : (25 : Int)^2 = 625 := by decide
example : (35 : Int)^2 = 1225 := by decide
example : (45 : Int)^2 = 2025 := by decide
example : (55 : Int)^2 = 3025 := by decide
example : (65 : Int)^2 = 4225 := by decide
example : (75 : Int)^2 = 5625 := by decide
example : (85 : Int)^2 = 7225 := by decide
example : (95 : Int)^2 = 9025 := by decide
example : (-5 : Int)^2 = 25 := by decide
example : (-15 : Int)^2 = 225 := by decide
example : (-25 : Int)^2 = 625 := by decide
example : (-35 : Int)^2 = 1225 := by decide

#print axioms square_ending_in_5
#print axioms last_two_digits
#print axioms consecutive_product_even
#print axioms square_modulo_200
#print axioms any_integer_ending_in_5

def main : IO Unit := do
  IO.println "Square ending in 5 - version 1.0.0.0.2"
  IO.println "======================================"
  for i in List.range 19 do
    let n : Int := Int.ofNat i - 9
    let x := 10 * n + 5
    IO.println s!"{x} * {x} = {x * x}"
  IO.println ""
  IO.println "All five mathematical theorems accepted."
  IO.println "QED."
