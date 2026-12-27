
# fpmx strict typing

fpmx strict typing is a simple convenience module for pydantic.

How to load the module:
```hy
; via loader:
(require fpmx.loader [load_fpmx])
(load_fpmx "strict_types")
```

Basic pydantic workflow:
you create classes inheriting from BaseModel, and fields are validated
upon object creation (by type or whatever user requests).

# Full list of exported objects

|object|type|description|
|------|----|-----------|
| `BaseModel`     | class (pydantic)   | pydantic decorator for type-checking functions' args
| `StrictInt`     | class (pydantic)   | will still be of int type, but will perform a pydantic typecheck when the variable is created
| `StrictStr`     | class (pydantic)   | will still be of str type, but will perform a pydantic typecheck when the variable is created
| `StrictFloat`   | class (pydantic)   | will still be of float type, but will perform a pydantic typecheck when the variable is created
| `StrictNumber`  | class (fpmx)       | defined as Union[StrictInt, StrictFloat], that's it
| `validate_call` | function (pydantic)| decorator for type-checking functions' args
| `validateF`     | function (fpmx)    | simply validate_call(...) with the option `validate_return=True` (thus it also validates return type)


