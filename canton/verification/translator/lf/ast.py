"""Typed Daml-LF 2 AST. Names are resolved; interned tables are expanded."""

from __future__ import annotations

from dataclasses import dataclass, field


@dataclass(frozen=True)
class QualifiedName:
    package_id: str
    module: tuple[str, ...]
    name: tuple[str, ...]

    def __str__(self) -> str:
        return f"{'.'.join(self.module)}:{'.'.join(self.name)}"


# Kinds


@dataclass(frozen=True)
class KindStar:
    pass


@dataclass(frozen=True)
class KindNat:
    pass


@dataclass(frozen=True)
class KindArrow:
    params: tuple[object, ...]
    result: object


# Types. Applied forms are normalised to TypeApp chains.


@dataclass(frozen=True)
class TypeVar:
    name: str


@dataclass(frozen=True)
class TypeCon:
    tycon: QualifiedName


@dataclass(frozen=True)
class TypeSyn:
    tysyn: QualifiedName
    args: tuple[object, ...]


@dataclass(frozen=True)
class TypeBuiltin:
    builtin: str


@dataclass(frozen=True)
class TypeForall:
    vars: tuple[tuple[str, object], ...]
    body: object


@dataclass(frozen=True)
class TypeStruct:
    fields: tuple[tuple[str, object], ...]


@dataclass(frozen=True)
class TypeNat:
    value: int


@dataclass(frozen=True)
class TypeApp:
    fun: object
    arg: object


# Expressions


@dataclass(frozen=True, eq=False)
class ExprVar:
    name: str


@dataclass(frozen=True, eq=False)
class ExprVal:
    value: QualifiedName


@dataclass(frozen=True, eq=False)
class ExprBuiltinFunction:
    builtin: str


@dataclass(frozen=True, eq=False)
class ExprBuiltinCon:
    con: str


@dataclass(frozen=True, eq=False)
class ExprLiteral:
    kind: str
    value: object


@dataclass(frozen=True, eq=False)
class ExprRecCon:
    tycon: QualifiedName
    type_args: tuple[object, ...]
    fields: tuple[tuple[str, object], ...]


@dataclass(frozen=True, eq=False)
class ExprRecProj:
    tycon: QualifiedName
    type_args: tuple[object, ...]
    field: str
    record: object


@dataclass(frozen=True, eq=False)
class ExprRecUpd:
    tycon: QualifiedName
    type_args: tuple[object, ...]
    field: str
    record: object
    update: object


@dataclass(frozen=True, eq=False)
class ExprVariantCon:
    tycon: QualifiedName
    type_args: tuple[object, ...]
    constructor: str
    argument: object


@dataclass(frozen=True, eq=False)
class ExprEnumCon:
    tycon: QualifiedName
    constructor: str


@dataclass(frozen=True, eq=False)
class ExprStructCon:
    fields: tuple[tuple[str, object], ...]


@dataclass(frozen=True, eq=False)
class ExprStructProj:
    field: str
    struct: object


@dataclass(frozen=True, eq=False)
class ExprStructUpd:
    field: str
    struct: object
    update: object


@dataclass(frozen=True, eq=False)
class ExprApp:
    fun: object
    args: tuple[object, ...]


@dataclass(frozen=True, eq=False)
class ExprTyApp:
    expr: object
    types: tuple[object, ...]


@dataclass(frozen=True, eq=False)
class ExprAbs:
    params: tuple[tuple[str, object], ...]
    body: object


@dataclass(frozen=True, eq=False)
class ExprTyAbs:
    params: tuple[tuple[str, object], ...]
    body: object


@dataclass(frozen=True)
class PatternDefault:
    pass


@dataclass(frozen=True)
class PatternVariant:
    tycon: QualifiedName
    constructor: str
    binder: str


@dataclass(frozen=True)
class PatternEnum:
    tycon: QualifiedName
    constructor: str


@dataclass(frozen=True)
class PatternBuiltinCon:
    con: str


@dataclass(frozen=True)
class PatternNil:
    pass


@dataclass(frozen=True)
class PatternCons:
    head: str
    tail: str


@dataclass(frozen=True)
class PatternNone:
    pass


@dataclass(frozen=True)
class PatternSome:
    binder: str


@dataclass(frozen=True, eq=False)
class CaseAlternative:
    pattern: object
    body: object


@dataclass(frozen=True, eq=False)
class ExprCase:
    scrutinee: object
    alternatives: tuple[CaseAlternative, ...]


@dataclass(frozen=True, eq=False)
class Binding:
    name: str
    type: object
    bound: object


@dataclass(frozen=True, eq=False)
class ExprLet:
    bindings: tuple[Binding, ...]
    body: object


@dataclass(frozen=True, eq=False)
class ExprNil:
    element_type: object


@dataclass(frozen=True, eq=False)
class ExprCons:
    element_type: object
    front: tuple[object, ...]
    tail: object


@dataclass(frozen=True, eq=False)
class ExprOptionalNone:
    element_type: object


@dataclass(frozen=True, eq=False)
class ExprOptionalSome:
    element_type: object
    value: object


@dataclass(frozen=True, eq=False)
class ExprToAny:
    type: object
    expr: object


@dataclass(frozen=True, eq=False)
class ExprFromAny:
    type: object
    expr: object


@dataclass(frozen=True, eq=False)
class ExprTypeRep:
    type: object


@dataclass(frozen=True, eq=False)
class ExprToAnyException:
    type: object
    expr: object


@dataclass(frozen=True, eq=False)
class ExprFromAnyException:
    type: object
    expr: object


@dataclass(frozen=True, eq=False)
class ExprThrow:
    return_type: object
    exception_type: object
    exception: object


@dataclass(frozen=True, eq=False)
class ExprToInterface:
    interface: QualifiedName
    template: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class ExprFromInterface:
    interface: QualifiedName
    template: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class ExprUnsafeFromInterface:
    interface: QualifiedName
    template: QualifiedName
    contract_id: object
    expr: object


@dataclass(frozen=True, eq=False)
class ExprCallInterface:
    interface: QualifiedName
    method: str
    expr: object


@dataclass(frozen=True, eq=False)
class ExprViewInterface:
    interface: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class ExprSignatoryInterface:
    interface: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class ExprObserverInterface:
    interface: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class ExprInterfaceTemplateTypeRep:
    interface: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class ExprToRequiredInterface:
    required: QualifiedName
    requiring: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class ExprFromRequiredInterface:
    required: QualifiedName
    requiring: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class ExprUnsafeFromRequiredInterface:
    required: QualifiedName
    requiring: QualifiedName
    contract_id: object
    expr: object


@dataclass(frozen=True, eq=False)
class ExprUpdate:
    update: object


@dataclass(frozen=True, eq=False)
class ExprExperimental:
    name: str
    type: object


# Updates


@dataclass(frozen=True, eq=False)
class UpdatePure:
    type: object
    expr: object


@dataclass(frozen=True, eq=False)
class UpdateBlock:
    bindings: tuple[Binding, ...]
    body: object


@dataclass(frozen=True, eq=False)
class UpdateCreate:
    template: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class UpdateCreateInterface:
    interface: QualifiedName
    expr: object


@dataclass(frozen=True, eq=False)
class UpdateExercise:
    template: QualifiedName
    choice: str
    contract_id: object
    argument: object


@dataclass(frozen=True, eq=False)
class UpdateExerciseInterface:
    interface: QualifiedName
    choice: str
    contract_id: object
    argument: object
    guard: object | None


@dataclass(frozen=True, eq=False)
class UpdateFetch:
    template: QualifiedName
    contract_id: object


@dataclass(frozen=True, eq=False)
class UpdateFetchInterface:
    interface: QualifiedName
    contract_id: object


@dataclass(frozen=True, eq=False)
class UpdateGetTime:
    pass


@dataclass(frozen=True, eq=False)
class UpdateEmbedExpr:
    type: object
    body: object


@dataclass(frozen=True, eq=False)
class UpdateTryCatch:
    return_type: object
    try_expr: object
    binder: str
    catch_expr: object


@dataclass(frozen=True, eq=False)
class UpdateLedgerTimeLt:
    expr: object


@dataclass(frozen=True, eq=False)
class UpdateUnsupported:
    form: str


# Definitions


@dataclass(frozen=True, eq=False)
class DataTypeDef:
    name: QualifiedName
    params: tuple[tuple[str, object], ...]
    serializable: bool
    shape: str  # record | variant | enum | interface
    fields: tuple[tuple[str, object], ...]  # record fields or variant constructors
    enum_constructors: tuple[str, ...] = ()


@dataclass(frozen=True, eq=False)
class TypeSynDef:
    name: QualifiedName
    params: tuple[tuple[str, object], ...]
    type: object


@dataclass(frozen=True, eq=False)
class ValueDef:
    name: QualifiedName
    type: object
    expr: object


@dataclass(frozen=True, eq=False)
class ChoiceDef:
    name: str
    consuming: bool
    controllers: object
    observers: object | None
    authorizers: object | None
    self_binder: str
    arg_binder: str
    arg_type: object
    return_type: object
    update: object


@dataclass(frozen=True, eq=False)
class InterfaceInstanceDef:
    interface: QualifiedName
    methods: tuple[tuple[str, object], ...]
    view: object


@dataclass(frozen=True, eq=False)
class TemplateDef:
    name: QualifiedName
    param: str
    precondition: object | None
    signatories: object
    observers: object
    choices: tuple[ChoiceDef, ...]
    key: object | None
    implements: tuple[InterfaceInstanceDef, ...]


@dataclass(frozen=True, eq=False)
class InterfaceMethodDef:
    name: str
    type: object


@dataclass(frozen=True, eq=False)
class InterfaceDef:
    name: QualifiedName
    param: str
    methods: tuple[InterfaceMethodDef, ...]
    choices: tuple[ChoiceDef, ...]
    view: object
    requires: tuple[QualifiedName, ...]


@dataclass(frozen=True, eq=False)
class ExceptionDef:
    name: QualifiedName
    message: object


@dataclass(eq=False)
class PackageDef:
    package_id: str
    name: str
    version: str
    lf_minor: str
    data_types: dict[QualifiedName, DataTypeDef] = field(default_factory=dict)
    synonyms: dict[QualifiedName, TypeSynDef] = field(default_factory=dict)
    values: dict[QualifiedName, ValueDef] = field(default_factory=dict)
    templates: dict[QualifiedName, TemplateDef] = field(default_factory=dict)
    interfaces: dict[QualifiedName, InterfaceDef] = field(default_factory=dict)
    exceptions: dict[QualifiedName, ExceptionDef] = field(default_factory=dict)
