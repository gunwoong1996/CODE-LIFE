# Validated introductory Python subset. Never pass unchecked text to exec.
import ast as a
import json, sys, base64, operator

class Feedback(Exception):
    pass

ops={a.Add:operator.add,a.Sub:operator.sub,a.Mult:operator.mul,a.FloorDiv:operator.floordiv,a.Div:operator.truediv,a.Mod:operator.mod}
allowed=(a.Module,a.Assign,a.Expr,a.Name,a.Load,a.Store,a.Constant,a.Call,a.BinOp,a.UnaryOp,a.USub,a.UAdd,a.If,a.For,a.Compare,a.Lt,a.LtE,a.Gt,a.GtE,a.Eq,a.NotEq,*ops)

def checked(op,l,r):
    if isinstance(l,str) or isinstance(r,str):
        if op!='Add' or not isinstance(l,str) or not isinstance(r,str):
            raise Feedback('문자열끼리는 +로 이어 보세요. 숫자에는 따옴표를 붙이지 않아요.')
    v=ops[getattr(a,op)](l,r)
    if (isinstance(v,str) and len(v)>500) or (not isinstance(v,str) and abs(v)>10**12):
        raise Feedback('계산 결과가 너무 커요. 더 작은 값으로 연습하세요.')
    return v

class Guard(a.NodeTransformer):
    def visit_BinOp(self,n):
        self.generic_visit(n)
        return a.copy_location(a.Call(a.Name('_calc',a.Load()),[a.Constant(type(n.op).__name__),n.left,n.right],[]),n)

def run(code):
    if len(code)>1200: raise Feedback('한 번에 1200자까지 연습할 수 있어요.')
    tree=a.parse(code)
    nodes=list(a.walk(tree))
    if len(nodes)>250 or sum(isinstance(n,a.For) for n in nodes)>1:
        raise Feedback('한 번에 짧은 코드와 for문 한 개만 실행할 수 있어요.')
    def require(b,msg):
        if not b: raise Feedback(msg)
    for n in nodes:
        require(type(n) in allowed,'이번 실습은 print, 변수, 사칙연산, 비교, if, for와 range만 지원해요.')
        if isinstance(n,a.Constant):
            require(type(n.value) in (str,int,bool) and (type(n.value)!=int or abs(n.value)<=10**9),'문자열이나 작은 정수를 입력하세요.')
        if isinstance(n,a.Name):
            require(not n.id.startswith('_') and not (isinstance(n.ctx,a.Store) and n.id in ('print','range')),'다른 변수 이름을 사용하세요.')
        if isinstance(n,a.Call):
            require(isinstance(n.func,a.Name) and n.func.id in ('print','range') and not n.keywords,'print와 range만 호출할 수 있어요.')
        if isinstance(n,a.For):
            require(isinstance(n.iter,a.Call) and n.iter.func.id=='range','for 다음에 in range(...)를 써 보세요.')
    lines=[]
    def show(*args):
        require(len(lines)<40 and all(type(x) in (str,int,bool,float) for x in args),'출력은 문자와 숫자로 40줄까지 가능해요.')
        line=' '.join(map(str,args))
        require(len(line)<=500,'한 줄을 더 짧게 출력해 주세요.')
        lines.append(line)
    def repeat(*args):
        r=range(*args)
        require(len(r)<=30,'반복 횟수를 30회 이내로 줄여 주세요.')
        return r
    tags={type(n).__name__ for n in nodes}
    if any(isinstance(n,a.Name) and isinstance(n.ctx,a.Load) and n.id not in ('print','range') for n in nodes):tags.add('Read')
    exec(compile(a.fix_missing_locations(Guard().visit(tree)),'main.py','exec'),{'__builtins__':{},'print':show,'range':repeat,'_calc':checked})
    return {'text':'\n'.join(lines),'tags':sorted(tags)}

def answer(code):
    try:return run(code)
    except Feedback as e:msg=str(e)
    except IndentationError as e:msg=f'{e.lineno}번째 줄 앞에 공백 네 칸을 넣었는지 확인하세요.'
    except SyntaxError as e:msg=f'{e.lineno}번째 줄의 괄호, 따옴표, 콜론을 확인하세요.'
    except NameError as e:msg=f'{e.name} 이름을 찾지 못했어요. 먼저 값을 넣거나 글자라면 따옴표로 감싸세요.'
    except ZeroDivisionError:msg='0으로 나눌 수 없어요.'
    except (ValueError,TypeError,OverflowError,RecursionError):msg='계산에 쓰는 값의 종류와 범위를 확인하세요.'
    return {'error':msg}

if __name__=='__main__':
    print(json.dumps(answer(base64.b64decode(sys.argv[1]).decode('utf8'))))
