-- @imports
import Std
namespace Courier

-- @turn
inductive Turn where
  | east | west
open Turn

def back : Turn → Turn
  | east => west
  | west => east

theorem twice (d : Turn) : back (back d) = d := by
  cases d <;> rfl

-- @term
theorem relay {A B C : Prop} (f : A → B) (g : B → C) :
    A → C := fun x => g (f x)

-- @compose
theorem same (a b c : Turn) (p : a = b) (q : b = c) :
    back a = back c :=
  congrArg back (p.trans q)

-- @path
theorem lift (a b : Turn) (p : a = b) : back a = back b :=
  congrArg back p

theorem asFunction : (fun d => back (back d)) = (fun d => d) :=
  funext twice

-- @transport
def move (P : Turn → Type) (a b : Turn) (p : a = b) (x : P a) :
    P b := p ▸ x

theorem stay (P : Turn → Type) (a : Turn) (x : P a) :
    move P a a rfl x = x := rfl

-- @witness
def dispatch (d : Turn) : {e : Turn // back e = d} :=
  ⟨back d, twice d⟩

def choose (d : Turn) : Turn := (dispatch d).val

theorem receipt (d : Turn) : ∃ e, back e = d :=
  ⟨back d, twice d⟩

theorem forget {A B : Type} (f : A → B) (t : Nonempty A) :
    Nonempty B := t.elim fun a => ⟨f a⟩

-- @agree
theorem agree {P : Prop} (x y : P) : x = y := rfl

-- @cost
def fare (n : Nat) : Nat := n + 2

theorem within (n cap : Nat) (h : n + 3 ≤ cap) :
    fare n ≤ cap := by
  unfold fare
  omega

-- @route
inductive Route where
  | stop
  | go (d : Turn) (r : Route)
open Route

def join : Route → Route → Route
  | stop, s => s
  | go d r, s => go d (join r s)

-- @unit
theorem finish (r : Route) : join r stop = r := by
  induction r with
  | stop => rfl
  | go d r ih => exact congrArg (go d) ih

-- @assoc
theorem group (r s t : Route) :
    join (join r s) t = join r (join s t) := by
  induction r with
  | stop => rfl
  | go d r ih => simp only [join, ih]

-- @home
def home : Route → Route
  | stop => stop
  | go d r => join (home r) (go (back d) stop)

theorem undoJoin (r s : Route) :
    home (join r s) = join (home s) (home r) := by
  induction r with
  | stop => exact (finish (home s)).symm
  | go d r ih => simp only [join, home, ih, group]

-- @involution
theorem round (r : Route) : home (home r) = r := by
  induction r with
  | stop => rfl
  | go d r ih => simp only [home, undoJoin, join, twice, ih]

-- @walk
inductive Place where
  | cafe | pier | park
open Place

def step : Turn → Place → Place
  | east, cafe => pier
  | east, pier => park
  | east, park => cafe
  | west, cafe => park
  | west, park => pier
  | west, pier => cafe

def walk : Route → Place → Place
  | stop, x => x
  | go d r, x => walk r (step d x)

-- @cancel
theorem cancel (d : Turn) (x : Place) :
    step (back d) (step d x) = x := by
  cases d <;> cases x <;> rfl

-- @walkjoin
theorem walkJoin (r s : Route) (x : Place) :
    walk (join r s) x = walk s (walk r x) := by
  induction r generalizing x with
  | stop => rfl
  | go d r ih => exact ih (step d x)

-- @safe
theorem safe (r : Route) (x : Place) :
    walk (home r) (walk r x) = x := by
  induction r generalizing x with
  | stop => rfl
  | go d r ih =>
    change walk (join (home r) (go (back d) stop))
      (walk r (step d x)) = x
    rw [walkJoin, ih]
    exact cancel d x

-- @counter
def wrong (r : Route) := r

theorem passes (r : Route) : wrong (wrong r) = r := rfl

theorem misses :
    walk (wrong (go east stop)) (walk (go east stop) cafe) =
    park := rfl

-- @shortcut
def shortcut : Route → Place → Place
  | stop, x => x
  | go d r, x => step (back d) (shortcut r x)

theorem shortcutSafe (r : Route) (x : Place) :
    shortcut r (walk r x) = x := by
  induction r generalizing x with
  | stop => rfl
  | go d r ih =>
    simp only [shortcut, walk, ih, cancel]

-- @different
theorem different : park = cafe → False := by
  intro p
  cases p

-- @fusion
theorem coincide (r : Route) (x : Place) :
    walk (home r) x = shortcut r x := by
  induction r with
  | stop => rfl
  | go d r ih =>
    simp only [home, walkJoin, walk, shortcut, ih]

-- @order
theorem order (r : Route) (x : Place) :
    walk r (walk (home r) x) = x := by
  have h := safe (home r) x
  rw [round] at h
  exact h

-- @audit
#print axioms Courier.safe
#print axioms Courier.asFunction
end Courier
