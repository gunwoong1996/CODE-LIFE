"""CODE LIFE: restricted learning environment. Not an OS security sandbox."""
import ast
import base64
import builtins
import json
import math
import subprocess
import sys

MAX_CODE = 4096
TIMEOUT = 2
ALLOWED = (
    ast.Module, ast.Expr, ast.Assign, ast.AugAssign, ast.Load, ast.Store,
    ast.Name, ast.Constant, ast.Call, ast.keyword, ast.BinOp, ast.UnaryOp,
    ast.Add, ast.Sub, ast.Mult, ast.Div, ast.Mod, ast.FloorDiv, ast.Pow,
    ast.USub, ast.UAdd, ast.Not, ast.If, ast.IfExp, ast.BoolOp, ast.And,
    ast.Or, ast.For, ast.While, ast.Break, ast.Continue, ast.Pass,
    ast.Compare, ast.Lt, ast.LtE, ast.Gt, ast.GtE, ast.Eq, ast.NotEq,
    ast.In, ast.NotIn, ast.Is, ast.IsNot, ast.List, ast.Tuple, ast.Set,
    ast.Dict, ast.Subscript, ast.Slice, ast.Attribute, ast.JoinedStr,
    ast.FormattedValue, ast.FunctionDef, ast.Return, ast.arguments, ast.arg,
    ast.ClassDef, ast.ListComp, ast.DictComp, ast.SetComp, ast.comprehension,
    ast.Import, ast.ImportFrom, ast.alias,
)
SAFE_NAMES = (
    "abs all any bool dict enumerate float int len list max min pow range "
    "reversed round set sorted str sum tuple zip isinstance ord chr divmod"
).split()


class Feedback(Exception):
    pass


def limit_memory():
    """Attach this worker to a Windows job before processing student input."""
    import ctypes as c

    class Basic(c.Structure):
        _fields_ = [
            ("times", c.c_int64 * 2), ("flags", c.c_uint32),
            ("working_set", c.c_size_t * 2), ("active", c.c_uint32),
            ("affinity", c.c_size_t), ("priority", c.c_uint32),
            ("schedule", c.c_uint32),
        ]

    class Extended(c.Structure):
        _fields_ = [
            ("basic", Basic), ("io", c.c_uint64 * 6),
            ("process_memory", c.c_size_t), ("other", c.c_size_t * 3),
        ]

    kernel = c.WinDLL("kernel32", use_last_error=True)
    kernel.CreateJobObjectW.restype = c.c_void_p
    job = c.c_void_p(kernel.CreateJobObjectW(None, None))
    limits = Extended()
    limits.basic.flags = 0x100  # JOB_OBJECT_LIMIT_PROCESS_MEMORY
    limits.process_memory = 128 * 1024 * 1024
    if not (job and kernel.SetInformationJobObject(job, 9, c.byref(limits), c.sizeof(limits))
            and kernel.AssignProcessToJobObject(job, c.c_void_p(-1))):
        raise Feedback("실행 메모리 제한을 설정하지 못해 중단했어요. Windows 환경을 확인하세요.")


def math_only(name, globals=None, locals=None, fromlist=(), level=0):
    if name != "math" or level:
        raise Feedback("현재 가져올 수 있는 모듈은 math예요.")
    return math


def validate(tree):
    nodes = list(ast.walk(tree))
    if len(nodes) > 1100:
        raise Feedback("코드를 더 짧은 예제로 나눠 주세요.")
    for n in nodes:
        if type(n) not in ALLOWED:
            raise Feedback(f"{type(n).__name__} 문법은 아직 이 실습실에서 지원하지 않아요.")
        if isinstance(n, ast.Constant) and type(n.value) not in (str, int, float, bool, type(None)):
            raise Feedback("문자열, 숫자, 참·거짓, None을 사용할 수 있어요.")
        if isinstance(n, ast.Import) and any(alias.name != "math" for alias in n.names):
            raise Feedback("현재 가져올 수 있는 모듈은 math예요.")
        if isinstance(n, ast.ImportFrom) and (n.module != "math" or n.level):
            raise Feedback("from math import sqrt처럼 math 모듈만 사용할 수 있어요.")
        if isinstance(n, ast.alias) and (n.name == "*" or n.name.startswith("_")):
            raise Feedback("가져올 함수 이름을 직접 적어 주세요.")
        if isinstance(n, ast.Attribute) and (n.attr.startswith("_") or n.attr in ("format", "format_map")):
            raise Feedback("내부 속성은 사용할 수 없어요. 문자열 조합에는 f-string을 써 보세요.")
        if isinstance(n, ast.Name) and n.id.startswith("__"):
            raise Feedback("내부 이름은 사용할 수 없어요.")
        if isinstance(n, (ast.FunctionDef, ast.ClassDef)):
            if n.decorator_list or (n.name.startswith("__") and n.name != "__init__"):
                raise Feedback("기본 함수와 __init__을 사용한 클래스로 연습하세요.")
            if isinstance(n, ast.ClassDef) and (n.bases or n.keywords):
                raise Feedback("상속이 없는 기본 클래스부터 연습해 보세요.")
    tags = {type(n).__name__ for n in nodes}
    if any(isinstance(n, ast.Name) and isinstance(n.ctx, ast.Load) and n.id not in ("print", "range") for n in nodes):
        tags.add("Read")
    for node in nodes:
        if isinstance(node, ast.Call):
            if isinstance(node.func, ast.Name):
                tags.add("@" + node.func.id)
            elif isinstance(node.func, ast.Attribute):
                tags.add("@" + node.func.attr)
        if isinstance(node, ast.FunctionDef):
            if node.name == "__init__":
                tags.add("Init")
            if node.args.defaults:
                tags.add("Default")
    return sorted(tags)


def describe(value, depth=0):
    kind = type(value)
    if kind in (int, bool, float, str, type(None)):
        if kind is int and value.bit_length() > 256:
            return "큰 정수"
        return repr(value[:45] if kind is str else value)[:60]
    if depth >= 2:
        return "…"
    if kind in (list, tuple, dict, set):
        import itertools
        pairs = kind is dict
        items = value.items() if pairs else value
        parts = []
        for item in itertools.islice(items, 5):
            if pairs:
                k, v = item
                parts.append(describe(k, depth+1) + ": " + describe(v, depth+1))
            else:
                parts.append(describe(item, depth+1))
        if len(value) > 5:
            parts.append("…")
        marks = {list: "[]", tuple: "()", set: "{}", dict: "{}"}[kind]
        return (marks[0] + ", ".join(parts) + marks[1])[:86]
    return "<" + kind.__name__[:32] + ">"


def run(code, tracing=False):
    if len(code) > MAX_CODE:
        raise Feedback("한 번에 4096자까지 실행할 수 있어요.")
    tree = ast.parse(code, filename="main.py")
    tags = validate(tree)
    output = []

    def show(*args, sep=" ", end="\n"):
        text = sep.join(map(str, args)) + end
        output.append(text)
        if len(output) > 100 or sum(map(len, output)) > 8000:
            raise Feedback("출력 제한에 도달했어요. print를 100회, 총 8000자 이내로 줄여 주세요.")

    allowed = {name: getattr(builtins, name) for name in SAFE_NAMES}
    allowed.update(print=show, __build_class__=builtins.__build_class__, __import__=math_only)
    env = {"__builtins__": allowed, "__name__": "__main__"}
    steps = []
    refs = {}

    def record(frame, event, arg):
        if frame.f_code.co_filename != "main.py":
            return None
        if event not in ("line", "return"):
            return record
        if len(steps) >= 100:
            sys.settrace(None)
            return None
        values = []
        for name, value in frame.f_locals.items():
            if name.startswith(("_", ".")):
                continue
            ref = ""
            if type(value) in (list, dict, set, tuple):
                ref = " #" + str(refs.setdefault(id(value), len(refs)+1))
            values.append(name[:32] + "  [" + type(value).__name__[:24] + ref + "]  " + describe(value))
            if len(values) == 8:
                break
        steps.append([frame.f_lineno, frame.f_code.co_name[:40], event, values, "".join(output)[-140:]])
        return record

    compiled = compile(tree, "main.py", "exec")
    if tracing:
        sys.settrace(record)
    try:
        exec(compiled, env)
    finally:
        if tracing:
            sys.settrace(None)
    result = {"text": "".join(output).removesuffix("\n"), "tags": tags}
    if tracing:
        result["steps"] = steps
    return result


def worker():
    try:
        limit_memory()
        source = sys.stdin.buffer.read().decode("utf-8")
        return run(source, sys.argv[1] == "--trace-worker")
    except Feedback as exc:
        return {"error": str(exc)}
    except Exception as exc:
        hints = {
            IndentationError: "같은 블록의 들여쓰기 깊이를 맞춰 보세요.",
            TabError: "탭과 공백을 섞지 말고 공백으로 맞춰 보세요.",
            SyntaxError: "괄호, 따옴표와 콜론을 확인하세요.",
            NameError: "변수나 함수의 이름과 정의 순서를 확인하세요.",
            UnboundLocalError: "함수 안에서 값을 먼저 대입하세요.",
            ZeroDivisionError: "0으로 나눌 수 없어요.",
            IndexError: "첫 위치는 0이에요. 자료의 길이를 확인하세요.",
            KeyError: "딕셔너리에 해당 키가 있는지 확인하세요.",
            TypeError: "값의 자료형과 함수에 전달한 인수를 확인하세요.",
            AttributeError: "이 자료형에 해당 기능이 있는지 확인하세요.",
            ValueError: "변환할 값이나 함수의 입력 범위를 확인하세요.",
            RecursionError: "재귀 호출을 멈추는 조건을 확인하세요.",
            MemoryError: "자료 크기가 너무 커요. 더 작은 값으로 실행하세요.",
        }
        line = getattr(exc, "lineno", None)
        trace = exc.__traceback__
        while trace:
            if trace.tb_frame.f_code.co_filename == "main.py":
                line = trace.tb_lineno
            trace = trace.tb_next
        where = f"{line}행  ·  " if line else ""
        hint = hints.get(type(exc), "오류가 발생한 줄의 식과 입력값을 확인하세요.")
        if isinstance(exc, NameError) and exc.name:
            hint = f"'{exc.name}'을 사용하기 전에 값을 넣거나 함수를 정의했는지, 대소문자가 맞는지 확인하세요."
        elif isinstance(exc, SyntaxError) and "expected ':'" in exc.msg:
            hint = "조건문, 반복문, 함수나 클래스 선언 끝에 콜론(:)을 붙이세요."
        elif isinstance(exc, SyntaxError) and "never closed" in exc.msg:
            hint = "이 줄에서 연 괄호를 찾고 짝이 맞는 닫는 괄호를 추가하세요."
        elif isinstance(exc, IndexError):
            hint = "길이가 3이면 위치는 0, 1, 2예요. len으로 길이를 확인하세요."
        return {"line": line, "error": f"{where}{type(exc).__name__}: {str(exc)[:300]}\n{hint}"}


def supervise(encoded):
    try:
        code = base64.b64decode(encoded, validate=True)
        process = subprocess.run(
            [sys.executable, "-I", "-S", __file__, "--trace-worker" if sys.argv[2:] == ["--trace"] else "--worker"],
            input=code, capture_output=True, timeout=TIMEOUT,
            creationflags=subprocess.CREATE_NO_WINDOW,
        )
        if process.returncode == 0:
            return json.loads(process.stdout)
    except subprocess.TimeoutExpired:
        return {"error": "TimeoutError: 실행 시간이 2초를 넘었어요.\n반복문 종료 조건과 계산량을 확인하세요."}
    except (OSError, ValueError):
        pass
    return {"error": "실행이 중단됐어요. 데이터 크기와 메모리 사용량을 확인하세요."}


if __name__ == "__main__":
    result = worker() if sys.argv[1] in ("--worker", "--trace-worker") else supervise(sys.argv[1])
    print(json.dumps(result, ensure_ascii=True))
