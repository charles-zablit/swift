// RUN: %target-swift-frontend %s -module-name M -Onone -emit-ir -g -debug-info-format=codeview -o - | %FileCheck %s
// RUN: %target-swift-frontend %s -module-name M -Onone -emit-ir -g -o - | %FileCheck %s --check-prefix=DWARF

public class C {}

@inline(never) public func use<T>(_ x: T) {}

public func f(_ c: C) {
  weak var w: C? = c
  unowned let u = c
  unowned(unsafe) let uu = c
  use(w)
  use(u)
  use(uu)
}

// CodeView lowers a typedef to its underlying type, which would make these
// references look strong; emit the storage types as structs instead.
// CHECK-DAG: !DILocalVariable(name: "w",{{.*}} type: ![[W:[0-9]+]]
// CHECK-DAG: ![[W]] = !DICompositeType(tag: DW_TAG_structure_type, name: "$s1M1CCXSqXwD",{{.*}} identifier: "$s1M1CCXSqXwD")
// CHECK-DAG: !DILocalVariable(name: "u",{{.*}} type: ![[U:[0-9]+]]
// CHECK-DAG: ![[U]] = !DIDerivedType(tag: DW_TAG_const_type, baseType: ![[UNOWNED:[0-9]+]])
// CHECK-DAG: ![[UNOWNED]] = !DICompositeType(tag: DW_TAG_structure_type, name: "$s1M1CCXoD",{{.*}} identifier: "$s1M1CCXoD")
// CHECK-DAG: !DILocalVariable(name: "uu",{{.*}} type: ![[UU:[0-9]+]]
// CHECK-DAG: ![[UU]] = !DIDerivedType(tag: DW_TAG_const_type, baseType: ![[UNMANAGED:[0-9]+]])
// CHECK-DAG: ![[UNMANAGED]] = !DICompositeType(tag: DW_TAG_structure_type, name: "$s1M1CCXuD",{{.*}} identifier: "$s1M1CCXuD")

// DWARF-DAG: !DIDerivedType(tag: DW_TAG_typedef, name: "$s1M1CCXSqXwD",
// DWARF-DAG: !DIDerivedType(tag: DW_TAG_typedef, name: "$s1M1CCXoD",
// DWARF-DAG: !DIDerivedType(tag: DW_TAG_typedef, name: "$s1M1CCXuD",
