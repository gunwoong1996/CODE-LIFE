"""Build the supplemental bank with the same interpreter rules as the game."""
import ast
import json
import sys
from pathlib import Path

course = Path(__file__).resolve().parents[1] / "game/course"
sys.path.insert(0, str(course))
from runner import run

bank = []
projects = []
numbers = [2, 5, 9, 1, 4, 8]
lists = [[3, 1, 3], [8, 2], [5, 4, 7], [2, 2], [9, 8, 1], [1, 3, 6]]
strings = ["Code", "Life", "Day", "Moon", "Star", "Rain"]


def card(group, title, goal, args, values, solution, starter=""):
    samples = []
    for value in values:
        setup = f"{args} = {value!r}"
        result = run(setup + "\n" + solution)["text"]
        samples.append([setup, result])
    assert len(set(row[1] for row in samples)) > 1, title
    if len({row[1] for row in samples[:3]}) == 1:
        k = next(i for i,row in enumerate(samples) if row[1] != samples[0][1])
        samples[2],samples[k] = samples[k],samples[2]
    if starter and group is bank:
        goal = "초안의 오류를 고쳐 보세요. " + goal
    group.append([title, goal + " 결과를 출력하세요.", starter, samples, solution])


def six(args, values, prompts, expressions, template="print(@)"):
    for j, (goal, expr) in enumerate(zip(prompts.split("|"), expressions.split("|"), strict=True)):
        solution = template.replace("@", expr)
        starter = template.replace("@", "0") if j in (2, 5) else ""
        if starter == solution:
            starter = ""
        card(bank, ["기본", "응용", "오류 수정"][j % 3], goal, args, values, solution, starter)


six("s", strings, "s 그대로|s 뒤에 ! 붙이기|s 두 번 공백으로 분리|s 앞에 Hello와 공백|s를 대괄호로 감싸기|s와 끝을 한 칸 띄우기",
    "s|s+'!'|s,s|'Hello',s|'['+s+']'|s,'끝'")
six("n", numbers, "n보다 1 큰 값|n의 두 배|n에서 3 빼기|n의 제곱|n의 부호 뒤집기|n의 세 배에 1 더하기",
    "n+1|n*2|n-3|n*n|-n|n*3+1", "answer = @\nprint(answer)")
six("n", numbers, "n을 3으로 나눈 몫|n을 4로 나눈 나머지|n의 세제곱|n과 5 사이 거리|n을 2로 나눈 뒤 1 더하기|n개를 3개씩 포장할 최소 상자 수",
    "n//3|n%4|n**3|abs(n-5)|n/2+1|(n+2)//3")
six("n", numbers, "짝수 여부|5 이상 여부|3의 배수 여부|2~5 포함 여부|4보다 작으면 0 아니면 n|홀수만 두 배, 짝수는 그대로",
    "n%2==0|n>=5|n%3==0|2<=n<=5|0 if n<4 else n|n*2 if n%2 else n")
six("n", numbers, "1~n 합|1~n 제곱 합|1~n 짝수 개수|1~n 홀수 합|1~n 세 배의 합|1~n 중 3의 배수 합",
    "i|i*i|1 if i%2==0 else 0|i%2*i|3*i|i if i%3==0 else 0", "total = 0\nfor i in range(1,n+1):\n    total += @\nprint(total)")
six("s", strings, "첫 글자|끝 글자|처음 두 글자|마지막 두 글자|거꾸로 읽기|첫 글자부터 한 칸씩 건너뛰기",
    "s[0]|s[-1]|s[:2]|s[-2:]|s[::-1]|s[::2]")
six("s", strings, "모두 대문자|모두 소문자|o를 0으로 교체|a가 들어있는지|e로 끝나는지|글자를 -로 연결",
    "s.upper()|s.lower()|s.replace('o','0')|'a' in s|s.endswith('e')|'-'.join(s)")
six("a", lists, "첫 수|둘째 수|마지막 수|첫 두 수의 합|최댓값|최댓값과 최솟값 차이",
    "a[0]|a[1]|a[-1]|a[0]+a[1]|max(a)|max(a)-min(a)")
six("a", lists, "끝에 7 추가|맨 앞에 1 추가|마지막 원소 삭제|역순으로 변경|첫 원소 두 배|오름차순 정렬",
    "a.append(7)|a.insert(0,1)|a.pop()|a.reverse()|a[0]*=2|a.sort()", "@\nprint(a)")
six("a", lists, "각 원소에 1 더한 목록|각 수의 제곱 목록|각각 짝수인지 목록|각 수의 일의 자리|각 수를 문자로 바꾼 목록|각 수를 2로 나눈 몫 목록",
    "v+1|v*v|v%2==0|v%10|str(v)|v//2", "out = []\nfor v in a:\n    out.append(@)\nprint(out)")
six("t", list(map(tuple,lists)), "첫 두 값의 튜플|마지막 값|뒤집은 튜플|튜플의 합|끝에 0을 붙인 튜플|첫 값과 끝 값 튜플",
    "t[:2]|t[-1]|t[::-1]|sum(t)|t+(0,)|(t[0],t[-1])")
six("a", lists, "고유 값 개수|중복을 뺀 합|고유 값 오름차순 목록|2를 제외한 고유 값 정렬|2와 3 중 존재하는 값 정렬|중복으로 제거되는 수의 개수",
    "len(set(a))|sum(set(a))|sorted(set(a))|sorted(set(a)-{2})|sorted([x for x in set(a) if x in [2,3]])|len(a)-len(set(a))")
maps = [dict(A=n,B=10-n) for n in numbers]
six("d", maps, "A의 값|B의 값|A에서 B 빼기|두 값의 곱|A가 더 큰지|큰 값",
    "d['A']|d['B']|d['A']-d['B']|d['A']*d['B']|d['A']>d['B']|max(d.values())")
six("d", maps, "값 목록|키와 값 튜플 목록|값이 5 이상인 키만 남기고 나머지는 -로 표시한 목록|값을 두 배 한 목록|키 뒤에 숫자를 붙인 목록|홀수 여부 목록",
    "v|(k,v)|k if v>=5 else '-'|v*2|k+str(v)|v%2==1", "out = []\nfor k,v in d.items():\n    out.append(@)\nprint(out)")
six("a", lists, "정렬 후 두 번째 수|최댓값의 위치|첫 값 등장 횟수|첫 수와 끝 수가 같은지|최솟값을 뺀 합|뒤집고 첫 두 수만 목록으로",
    "sorted(a)[1]|a.index(max(a))|a.count(a[0])|a[0]==a[-1]|sum(a)-min(a)|a[::-1][:2]")
six("n", numbers, "0부터 n 직전까지 합|1부터 n까지 합|0부터 n 직전까지 제곱 합|n 미만 홀수 개수|n 미만 음이 아닌 짝수 합|0부터 n 직전까지 세제곱 합",
    "i|i+1|i**2|i%2|i if i%2==0 else 0|i**3","i = 0\ntotal = 0\nwhile i < n:\n    total += @\n    i += 1\nprint(total)")
six("n", numbers, "함수에서 n에 10 더하기|함수에서 n의 절반|함수에서 n 제곱|함수에서 n의 홀수 여부|함수에서 n만큼 별 찍기|함수에서 n에서 1 뺀 값의 제곱",
    "x+10|x/2|x*x|x%2==1|'*'*x|(x-1)**2","def show(x):\n    print(@)\nshow(n)")
six("a", lists, "합 반환|최솟값 반환|중복 제거 후 개수 반환|평균 반환|첫 두 값의 곱 반환|정렬 후 끝 두 값 목록 반환",
    "sum(x)|min(x)|len(set(x))|sum(x)/len(x)|x[0]*x[1]|sorted(x)[-2:]","def calc(x):\n    return @\nprint(calc(a))")
six("s", strings, "앞에 # 붙이기|글자 사이 공백 넣기|소문자 뒤에 .py 붙이기|첫 글자와 길이 이어 쓰기|글자 사이 / 넣기|대문자와 소문자를 :로 연결",
    "'#'+s|' '.join(s)|s.lower()+'.py'|s[0]+str(len(s))|'/'.join(s)|s.upper()+':'+s.lower()")
six("a", lists, "짝수 목록|홀수 목록|4 이상만 목록으로|두 배로 만든 목록|제곱의 합|중복 없이 제곱해 오름차순 목록",
    "[v for v in a if v%2==0]|[v for v in a if v%2]|[v for v in a if v>=4]|[v*2 for v in a]|sum([v*v for v in a])|sorted([v*v for v in set(a)])")
six("a", lists, "내림차순 목록|상위 두 값 내림차순|3이 있는지|최솟값 위치|가장 큰 고유 값 두 개 오름차순 목록|정렬한 값과 원래 값이 같은지",
    "sorted(a,reverse=True)|sorted(a,reverse=True)[:2]|3 in a|a.index(min(a))|sorted(set(a))[-2:]|a==sorted(a)")
six("a", lists, "위치와 값의 튜플 목록|1부터 번호 붙인 튜플 목록|각 원소와 역순 원소의 쌍 목록|위치별 값 사전|인접한 원소 쌍 목록|원소별 빈도 사전",
    "list(enumerate(a))|list(enumerate(a,1))|list(zip(a,a[::-1]))|dict(enumerate(a))|list(zip(a,a[1:]))|dict([(v,a.count(v)) for v in a])")
six("n", numbers, "제곱근을 소수 둘째 자리까지 반올림|절반 올림|3으로 나누고 내림|6과 최대공약수|n의 팩토리얼|n 제곱의 제곱근",
    "round(math.sqrt(n),2)|math.ceil(n/2)|math.floor(n/3)|math.gcd(n,6)|math.factorial(n)|math.sqrt(n**2)","import math\nprint(@)")
six("n", numbers, "객체의 수량|수량의 두 배|수량당 500원인 총액|10개 중 남은 개수|3개씩 묶은 묶음 수|3개씩 묶고 남은 수",
    "self.qty|self.qty*2|self.qty*500|10-self.qty|self.qty//3|self.qty%3","class Box:\n    def __init__(self,x):\n        self.qty = x\n    def read(self):\n        return @\nprint(Box(n).read())")
six("a", lists, "매출 a 중 3 이상 합계|최저 매출을 모두 뺀 합|첫날 대비 마지막 날 증감|매출 5 이상인 날의 번호 목록(1부터)|매출 순위별 고유 값 내림차순|누적 매출 목록",
    "sum([v for v in a if v>=3])|sum([v for v in a if v!=min(a)])|a[-1]-a[0]|[i+1 for i,v in enumerate(a) if v>=5]|sorted(set(a),reverse=True)|[sum(a[:i+1]) for i in range(len(a))]")

for name, goal, expr in [
    ("알바 · 교대 정산","근무 시간 목록 a에서 매일 4시간까지 시급 10, 초과분은 15로 합산","sum([min(v,4)*10+max(v-4,0)*15 for v in a])"),
    ("알바 · 재주문","재고 a를 각 5개 이상으로 만들 추가 주문 수량 목록","[max(0,5-v) for v in a]"),
    ("기업 · 서버 경보","응답 시간 a가 4를 넘는 서버의 번호 목록(0부터)","[i for i,v in enumerate(a) if v>4]"),
    ("기업 · 송장 대조","송장 번호 a 중 중복된 번호만 한 번씩 정렬한 목록","sorted([v for v in set(a) if a.count(v)>1])"),
    ("배송 · 배차","짐 무게 a의 합을 용량 5인 차량으로 나눠 싣는 최소 대수","(sum(a)+4)//5"),
    ("교무처 · 재시험","점수 a에서 4점 미만만 오름차순 목록","sorted([v for v in a if v<4])"),
    ("편집국 · 지면","기사 길이 a를 각각 3단위로 올림한 분량 목록","[(v+2)//3*3 for v in a]"),
    ("약속 · 공통 시간","가능 시간 a와 1, 3, 5 중 겹치는 시간을 중복 없이 정렬한 목록","sorted([x for x in set(a) if x in [1,3,5]])"),
    ("판매 · 묶음 할인","가격 a에서 가장 저렴한 한 개를 무료로 하고 나머지 금액 합산","sum(a)-min(a)"),
    ("운영 · 피크 시간","방문자 수 a에서 최대 방문 시간의 모든 위치 목록(0부터)","[i for i,v in enumerate(a) if v==max(a)]"),
    ("관제 · 이상 탐지","수치 a에서 이웃한 두 수의 차이 절댓값 중 최댓값","max([abs(x-y) for x,y in zip(a,a[1:])])"),
    ("스포츠 · 순위","기록 a에서 각 값보다 큰 기록 개수에 1을 더한 순위 목록","[1+len([w for w in a if w>v]) for v in a]"),
    ("예산 · 한도","지출 a의 누적 합이 5를 초과한 날의 번호 목록(1부터)","[i for i in range(1,len(a)+1) if sum(a[:i])>5]"),
    ("창고 · 바코드","숫자 a를 이어 쓰고 마지막에 합의 일의 자리 붙이기","''.join([str(v) for v in a])+str(sum(a)%10)"),
    ("교통 · 요금","거리 a마다 2까지 기본료 5, 이후 단위당 2를 더한 총 운임","sum([5+max(v-2,0)*2 for v in a])"),
    ("회계 · 배분","총 100을 비율 a대로 나눠 각자 몫을 내림한 목록","[100*v//sum(a) for v in a]"),
    ("기업 · 재고 예측","판매량 a의 마지막 두 값 평균을 올림하고 안전 재고 2 추가","(sum(a[-2:])+1)//2+2"),
]:
    card(projects,name,goal,"a",lists,"print("+expr+")")

levels = []
for line in (course/"lessons.txt").read_text(encoding="utf8").splitlines():
    if not line or line.startswith("#"):
        continue
    row = line.replace("\\n","\n").split("|")
    tree = ast.parse(row[4])
    complexity = len(list(ast.walk(tree))) + 5 * row[4].count("\n")
    levels.append(0 if complexity < 12 else 1 if complexity < 32 else 2)
assert len(levels)==175 and len(bank)==150 and len(projects)==17
print("175 difficulty bands", [levels.count(i) for i in range(3)], "samples", (len(bank)+len(projects))*6)
target = course/"extension.txt"
data = json.dumps([projects,bank,levels], ensure_ascii=False,indent=1)+"\n"
if "--check" in sys.argv:
    assert target.read_text(encoding="utf8") == data
else:
    target.write_text(data,encoding="utf8",newline="\n")
