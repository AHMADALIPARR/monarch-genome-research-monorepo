module Geometry
open util/integer

fun scales : set Int { { b: Int | b >= 0 and b <= 2 } }
fun entry[b, i: Int]: Int { i = 0 implies -1 else mul[b,b] }
fun determinant[b: Int]: Int {
  mul[mul[entry[b,0], entry[b,1]], mul[entry[b,2], entry[b,3]]]
}
assert NondegenerateUnconditional {
  all b: scales | determinant[b] != 0
}
assert DeterminantPreservedNonzero {
  all b: scales | b != 0 implies determinant[b] = determinant[1]
}
assert NondegenerateConditional {
  all b: scales | b != 0 implies determinant[b] != 0
}
assert SignaturePreserved {
  all b: scales | b != 0 implies (
    entry[b,0] < 0 and (all i: 1 + 2 + 3 | entry[b,i] > 0)
  )
}
pred AtTwoWitness {
  determinant[1] = -1
  determinant[2] = -64
  entry[2,0] = -1
  all i: 1 + 2 + 3 | entry[2,i] = 4
}

check NondegenerateUnconditional for 8 Int expect 1
check DeterminantPreservedNonzero for 8 Int expect 1
check NondegenerateConditional for 8 Int expect 0
check SignaturePreserved for 8 Int expect 0
run AtTwoWitness for 8 Int expect 1
