# Tra cứu phương thức và hàm Python: `list`, `tuple`, `dict`, `set` và Built-ins

> **Phạm vi:** Python 3.14 (ngữ nghĩa chuẩn; ví dụ chủ yếu áp dụng từ Python 3.9 trở lên). Tài liệu bao gồm các **phương thức công khai thông dụng** của bốn kiểu dữ liệu, những **hàm tích hợp sẵn** có liên quan và **đầy đủ 71 tên trong danh mục Built-in Functions** của Python 3.14. Không liệt kê toàn bộ phương thức đặc biệt dạng `__dunder__`.
>
> **Quy ước:** `L` là `list`, `T` là `tuple`, `D` là `dict`, `S` là `set`; `x`, `y` là phần tử; `it` là iterable; `k`, `v` là khóa và giá trị. **Method** gọi trên đối tượng (`L.append(x)`); **built-in function** gọi trực tiếp (`len(L)`). Các phương thức cập nhật trực tiếp thường trả về `None`, không phải collection sau khi sửa.

## 1. Phương thức và hàm của `list`

`list` là **dãy có thứ tự, có thể thay đổi (mutable)**, chấp nhận phần tử trùng lặp, hỗ trợ truy cập bằng chỉ số và slicing.

| Phương thức | Mô tả |
|---|---|
| `L.append(x)` | Thêm **một phần tử** `x` vào cuối list; sửa tại chỗ, trả về `None`. Nếu `x` là một list, list đó được thêm như **một phần tử**. |
| `L.extend(it)` | Nối **từng phần tử** từ iterable `it` vào cuối `L`; sửa tại chỗ, trả về `None`. |
| `L.insert(i, x)` | Chèn `x` **trước** vị trí chỉ số `i`; sửa tại chỗ, trả về `None`. |
| `L.remove(x)` | Xóa **lần xuất hiện đầu tiên** của `x`; phát sinh `ValueError` nếu không có; trả về `None`. |
| `L.pop(i=-1)` | Xóa **và trả về** phần tử tại chỉ số `i`; mặc định là phần tử cuối; `IndexError` nếu chỉ số không hợp lệ. |
| `L.clear()` | Xóa tất cả phần tử của list; sửa tại chỗ, trả về `None`. |
| `L.index(x, start=0, stop=...)` | Trả về chỉ số xuất hiện **đầu tiên** của `x` trong khoảng tìm kiếm; `ValueError` nếu không thấy. `stop` mặc định là cuối list. |
| `L.count(x)` | Đếm số lần xuất hiện của `x`. |
| `L.sort(key=None, reverse=False)` | Sắp xếp **tại chỗ**, ổn định (stable); `reverse=True` cho thứ tự giảm dần; trả về `None`. Các phần tử phải so sánh được theo khóa sắp xếp. |
| `L.reverse()` | Đảo thứ tự **tại chỗ**; trả về `None`. |
| `L.copy()` | Tạo **bản sao nông (shallow copy)**: list mới nhưng các phần tử lồng nhau vẫn được tham chiếu chung. |
| `len(L)` | Hàm built-in: trả về số phần tử. |
| `list(it)` | Hàm dựng kiểu: tạo list từ iterable; `list()` tạo list rỗng. |
| `sorted(L, key=None, reverse=False)` | Hàm built-in: trả về **list mới đã sắp xếp**, không sửa `L`. Khác với `L.sort()`. |
| `reversed(L)` | Hàm built-in: trả về **iterator** duyệt theo thứ tự ngược; dùng `list(reversed(L))` nếu cần list mới. |
| `min(L)` / `max(L)` | Lấy phần tử nhỏ nhất/lớn nhất; list phải không rỗng (trừ khi truyền `default=`) và các giá trị so sánh được. |
| `sum(L, start=0)` | Tính tổng phần tử kiểu số; không dùng để nối chuỗi hoặc nối list. |
| `any(L)` / `all(L)` | Kiểm tra có **ít nhất một** phần tử truthy / **mọi** phần tử truthy; `any([])` là `False`, `all([])` là `True`. |
| `enumerate(L, start=0)` | Trả về iterator tạo cặp `(index, value)` khi duyệt list. |
| `zip(L, other, ...)` | Trả về iterator ghép phần tử cùng vị trí từ nhiều iterable; mặc định dừng ở iterable ngắn nhất. |
| `map(func, L)` | Trả về iterator áp dụng `func` lên từng phần tử. |
| `filter(func, L)` | Trả về iterator giữ các phần tử mà `func(x)` truthy; `func=None` lọc theo truthiness. |
| `iter(L)` / `next(iterator)` | `iter(L)` tạo iterator; `next(...)` lấy phần tử kế tiếp, có thể phát sinh `StopIteration`. |
| `x in L` / `x not in L` | Toán tử kiểm tra phần tử có / không có trong list. |
| `L[i]` / `L[i:j:k]` | Truy cập theo chỉ số / tạo list mới từ lát cắt; `k` là bước nhảy và không được bằng 0. |
| `L[i] = x` / `del L[i]` | Thay thế / xóa phần tử tại chỉ số `i`. |
| `L[i:j] = it` / `del L[i:j]` | Thay thế / xóa một lát cắt; cho phép thay đổi độ dài list. |
| `L1 + L2` / `L * n` | Tạo list mới bằng nối hai list / lặp các **tham chiếu phần tử** `n` lần (không deep copy). |

**Ví dụ nhanh:**

```python
L = [3, 1, 2]
L.append(4)                 # L = [3, 1, 2, 4]
new_L = sorted(L)           # [1, 2, 3, 4], L không đổi
L.sort(reverse=True)       # L = [4, 3, 2, 1]
x = L.pop()                # x = 1; L = [4, 3, 2]
```

## 2. Phương thức và hàm của `tuple`

`tuple` là **dãy có thứ tự, bất biến (immutable)**, chấp nhận phần tử trùng lặp. Tuple chỉ có **hai phương thức công khai riêng phổ biến**: `count()` và `index()`.

| Phương thức | Mô tả |
|---|---|
| `T.count(x)` | Đếm số lần xuất hiện của `x` trong tuple. |
| `T.index(x, start=0, stop=...)` | Trả về chỉ số xuất hiện đầu tiên của `x` trong khoảng tìm kiếm; `ValueError` nếu không thấy. |
| `tuple(it)` | Hàm dựng kiểu: tạo tuple từ iterable; `tuple()` tạo tuple rỗng. |
| `len(T)` | Trả về số phần tử của tuple. |
| `min(T)` / `max(T)` | Trả về phần tử nhỏ nhất/lớn nhất nếu các phần tử so sánh được. |
| `sum(T, start=0)` | Tính tổng nếu các phần tử hỗ trợ phép cộng phù hợp (thường là số). |
| `sorted(T, key=None, reverse=False)` | Trả về **list mới**, không phải tuple, chứa các phần tử đã sắp xếp. |
| `reversed(T)` | Trả về iterator duyệt tuple từ cuối về đầu. |
| `enumerate(T, start=0)` | Trả về iterator `(index, value)`. |
| `any(T)` / `all(T)` | Kiểm tra có ít nhất một / mọi phần tử truthy. |
| `map(func, T)` / `filter(func, T)` | Trả về iterator biến đổi / lọc phần tử. |
| `zip(T, other, ...)` | Trả về iterator ghép các phần tử cùng vị trí. |
| `iter(T)` / `next(iterator)` | Tạo iterator / lấy phần tử tiếp theo. |
| `hash(T)` | Trả về hash **nếu mọi phần tử liên quan đều hashable**; tuple chứa list/dict/set thông thường không hashable. |
| `x in T` / `x not in T` | Toán tử kiểm tra thành viên. |
| `T[i]` / `T[i:j:k]` | Truy cập theo chỉ số / lấy lát cắt (kết quả là tuple). |
| `T1 + T2` / `T * n` | Tạo tuple mới bằng nối / lặp nội dung; không sửa tuple gốc. |
| `a, b = T` | Unpacking: gán các phần tử tuple cho biến; số lượng phần tử phải khớp, trừ khi dùng cú pháp `*rest`. |

**Ví dụ nhanh:**

```python
T = (10, 20, 10)
print(T.count(10))         # 2
print(T.index(20))         # 1
print(sorted(T))           # [10, 10, 20] (kiểu list)
print(tuple(sorted(T)))    # (10, 10, 20)
# T[0] = 99                # TypeError: tuple bất biến
```

**Chú ý:** Tuple bất biến **không có nghĩa** các object nằm bên trong cũng bất biến; ví dụ tuple chứa list thì list con vẫn có thể được chỉnh sửa.

## 3. Phương thức và hàm của `dictionary` (`dict`)

`dict` lưu các cặp **key → value**, có thể thay đổi. Key phải **hashable**; từ Python 3.7, thứ tự duyệt của `dict` được bảo đảm theo **thứ tự chèn khóa**. Key là duy nhất.

| Phương thức | Mô tả |
|---|---|
| `D.clear()` | Xóa toàn bộ cặp key–value; trả về `None`. |
| `D.copy()` | Tạo bản sao nông của dictionary. |
| `dict.fromkeys(it, value=None)` | Tạo dict mới từ các khóa của `it`, mọi khóa nhận **cùng một tham chiếu** tới `value`; thận trọng nếu `value` mutable. |
| `D.get(k, default=None)` | Lấy giá trị của khóa `k`; nếu không có, trả về `default` thay vì gây `KeyError`. |
| `D.items()` | Trả về **view động** gồm các cặp `(key, value)`; không phải list. |
| `D.keys()` | Trả về **view động** của các khóa. |
| `D.values()` | Trả về **view động** của các giá trị. |
| `D.pop(k, default)` | Xóa khóa `k` và trả về giá trị; nếu thiếu khóa, trả về `default` nếu đã cung cấp, nếu không thì `KeyError`. |
| `D.popitem()` | Xóa và trả về cặp `(key, value)` **được chèn sau cùng** (LIFO); `KeyError` nếu rỗng. |
| `D.setdefault(k, default=None)` | Trả giá trị nếu khóa tồn tại; nếu chưa có thì chèn `k: default` và trả `default`. |
| `D.update(other=..., **kwargs)` | Cập nhật từ mapping hoặc iterable các cặp; giá trị của khóa trùng bị ghi đè; sửa tại chỗ, trả về `None`. |
| `dict(...)` | Hàm dựng kiểu: tạo dictionary, ví dụ `dict(a=1)` hoặc `dict([('a', 1)])`. |
| `len(D)` | Trả về số lượng **cặp** key–value. |
| `list(D)` / `tuple(D)` / `set(D)` | Tạo collection gồm các **khóa** khi duyệt trực tiếp dictionary. |
| `sorted(D)` | Trả về list mới chứa các **khóa đã sắp xếp**; yêu cầu các khóa so sánh được. |
| `reversed(D)` | Iterator duyệt các khóa theo **thứ tự chèn ngược lại** (Python 3.8+). |
| `iter(D)` / `next(iterator)` | Tạo iterator duyệt các khóa / lấy khóa kế tiếp. |
| `min(D)` / `max(D)` | Mặc định tìm khóa nhỏ nhất/lớn nhất, **không phải giá trị**; muốn làm với giá trị dùng `D.values()`. |
| `k in D` / `k not in D` | Kiểm tra **sự tồn tại của khóa**, không kiểm tra value. |
| `D[k]` | Lấy giá trị theo khóa; gây `KeyError` nếu không tồn tại. |
| `D[k] = v` / `del D[k]` | Thêm/cập nhật một cặp key–value / xóa cặp có khóa `k`. |
| `D1 \| D2` | Toán tử hợp nhất dictionary (Python 3.9+): tạo dict mới, khóa trùng lấy giá trị từ `D2`. |
| `D1 \|= D2` | Toán tử cập nhật dictionary tại chỗ (Python 3.9+). |
| `enumerate(D)` | Trả về `(index, key)` theo thứ tự duyệt, không phải `(key, value)`. |
| `zip(D.keys(), D.values())` | Ghép khóa và giá trị thành từng cặp theo cùng thứ tự duyệt; thông thường dùng `D.items()` đơn giản hơn. |

**Ví dụ nhanh:**

```python
D = {'name': 'An', 'age': 20}
print(D.get('email', 'N/A'))   # N/A
D.update(age=21)
print(list(D.items()))         # [('name', 'An'), ('age', 21)]
print('name' in D)             # True (kiểm tra khóa)
```

**Chú ý:** `D.keys()`, `D.values()` và `D.items()` là các **view** phản ánh thay đổi của dict; `D.copy()` chỉ là bản sao nông. Khi duyệt và đồng thời thêm/xóa khóa, có thể phát sinh `RuntimeError` hoặc bỏ sót phần tử.

## 4. Phương thức và hàm của `set`

`set` là tập hợp **không có phần tử trùng lặp, không có thứ tự xác định**, có thể thay đổi. Phần tử phải **hashable**; set không hỗ trợ chỉ số hoặc slicing. `frozenset` là biến thể bất biến.

| Phương thức | Mô tả |
|---|---|
| `S.add(x)` | Thêm **một phần tử** `x`; không tạo phần tử trùng; trả về `None`. |
| `S.update(*others)` | Thêm từng phần tử từ **một hoặc nhiều iterable** vào `S`; sửa tại chỗ, trả về `None`. |
| `S.remove(x)` | Xóa phần tử `x`; nếu không tồn tại thì gây `KeyError`. |
| `S.discard(x)` | Xóa `x` nếu có; **không gây lỗi** nếu `x` không tồn tại. |
| `S.pop()` | Xóa và trả về một phần tử **bất kỳ**, không bảo đảm là phần tử đầu/cuối; `KeyError` nếu set rỗng. |
| `S.clear()` | Xóa toàn bộ phần tử; trả về `None`. |
| `S.copy()` | Tạo bản sao nông của set. |
| `S.union(*others)` | Trả về **set mới** chứa mọi phần tử thuộc `S` hoặc bất kỳ `others`; ký hiệu tập hợp là hợp. |
| `S.intersection(*others)` | Trả về **set mới** chứa các phần tử chung của `S` và mọi `others`. |
| `S.difference(*others)` | Trả về **set mới** chứa phần tử của `S` không nằm trong các `others`. |
| `S.symmetric_difference(other)` | Trả về **set mới** chứa phần tử nằm trong **đúng một** trong hai tập hợp. |
| `S.intersection_update(*others)` | Giữ lại phần tử chung ngay trong `S`; sửa tại chỗ, trả về `None`. |
| `S.difference_update(*others)` | Xóa khỏi `S` các phần tử có trong `others`; sửa tại chỗ, trả về `None`. |
| `S.symmetric_difference_update(other)` | Cập nhật `S` thành hiệu đối xứng với `other`; sửa tại chỗ, trả về `None`. |
| `S.issubset(other)` | Kiểm tra mọi phần tử của `S` đều có trong `other` (tập con, có thể bằng nhau). |
| `S.issuperset(other)` | Kiểm tra `S` chứa toàn bộ phần tử của `other` (tập cha, có thể bằng nhau). |
| `S.isdisjoint(other)` | `True` nếu `S` và `other` **không có phần tử chung**. |
| `set(it)` | Hàm dựng kiểu: tạo set từ iterable và loại bỏ phần tử trùng; `set()` tạo set rỗng (không phải `{}`). |
| `frozenset(it)` | Hàm dựng kiểu: tạo tập hợp bất biến; có thể dùng làm key nếu các phần tử phù hợp. |
| `len(S)` | Trả về số phần tử khác nhau. |
| `min(S)` / `max(S)` | Lấy phần tử nhỏ nhất/lớn nhất theo so sánh; set không rỗng và phần tử so sánh được. |
| `sum(S, start=0)` | Tổng các phần tử kiểu số; mỗi giá trị chỉ xuất hiện tối đa một lần trong set. |
| `sorted(S)` | Trả về **list mới** đã sắp xếp; đây là cách tạo thứ tự hiển thị ổn định nếu phần tử so sánh được. |
| `any(S)` / `all(S)` | Kiểm tra ít nhất một / mọi phần tử truthy. |
| `iter(S)` / `next(iterator)` | Tạo iterator / lấy phần tử tiếp theo; **không giả định thứ tự**. |
| `x in S` / `x not in S` | Kiểm tra phần tử thuộc / không thuộc tập hợp. |
| `S1 \| S2` / `S1 & S2` | Toán tử hợp / giao; với dạng toán tử nhị phân này, các toán hạng là set hoặc frozenset. |
| `S1 - S2` / `S1 ^ S2` | Toán tử hiệu / hiệu đối xứng; các toán hạng là set hoặc frozenset. |
| `S1 <= S2` / `S1 < S2` | Kiểm tra tập con / tập con thực sự (nhỏ hơn và không bằng). |
| `S1 >= S2` / `S1 > S2` | Kiểm tra tập cha / tập cha thực sự. |

**Ví dụ nhanh:**

```python
A = {1, 2, 3}
B = {3, 4}
print(A.union(B))                # {1, 2, 3, 4} (thứ tự hiển thị có thể khác)
print(A.intersection(B))         # {3}
print(A.difference(B))           # {1, 2}
A.discard(100)                   # Không lỗi
print(sorted(A))                 # [1, 2, 3]
```

**Chú ý:** Không có `S.append()` hoặc `S[0]`. Các **phương thức** như `S.union([1, 2])` nhận iterable, nhưng dạng **toán tử** `S | [1, 2]` sẽ không hợp lệ. `set.pop()` không có ý nghĩa ngăn xếp LIFO.

## 5. Các phương thức và hàm Python tích hợp sẵn (Built-in Functions)

Đây là danh sách **71 tên** được liệt kê trong tài liệu chính thức *Built-in Functions* của Python 3.14, theo **thứ tự chữ cái**. Một số tên là **hàm dựng kiểu/class có thể gọi**, một số là **decorator**, không nhất thiết đều là function object theo nghĩa chặt của `type(x)`.

| Phương thức | Mô tả |
|---|---|
| `abs(x)` | Trả về giá trị tuyệt đối; với số phức trả về độ lớn (magnitude). |
| `aiter(async_iterable)` | Lấy asynchronous iterator từ một async iterable. |
| `all(iterable)` | `True` nếu mọi phần tử truthy; iterable rỗng trả về `True`. |
| `anext(async_iterator, default=...)` | Lấy phần tử kế tiếp của async iterator dưới dạng awaitable; sử dụng với `await`. |
| `any(iterable)` | `True` nếu có ít nhất một phần tử truthy; iterable rỗng trả về `False`. |
| `ascii(obj)` | Tạo biểu diễn gần `repr(obj)` nhưng escape ký tự không thuộc ASCII. |
| `bin(n)` | Đổi số nguyên sang chuỗi nhị phân có tiền tố `0b`. |
| `bool(x=False)` | Chuyển giá trị theo quy tắc truthiness thành `True` hoặc `False`. |
| `breakpoint()` | Gọi hook của debugger; mặc định thường vào `pdb`. |
| `bytearray(source=...)` | Tạo dãy byte **mutable** (mỗi phần tử là số nguyên 0–255). |
| `bytes(source=...)` | Tạo dãy byte **immutable**. |
| `callable(obj)` | Kiểm tra đối tượng có khả năng được gọi bằng `()` hay không (không bảo đảm gọi thành công). |
| `chr(codepoint)` | Trả về ký tự Unicode tương ứng mã số, ví dụ `chr(65) == 'A'`. |
| `classmethod(func)` | Decorator biến phương thức thành class method; tham số ngầm định đầu tiên thường là `cls`. |
| `compile(source, filename, mode, ...)` | Biên dịch mã nguồn thành code object hoặc AST (tùy tùy chọn). |
| `complex(real=0, imag=0)` | Tạo số phức. |
| `delattr(obj, name)` | Xóa thuộc tính `name` của đối tượng (tương đương `del obj.name` khi tên biết trước). |
| `dict(...)` | Tạo dictionary mới từ mapping, các cặp hoặc keyword arguments. |
| `dir(obj)` | Trả về danh sách tên thuộc tính hữu ích cho nội quan (introspection); không bảo đảm đầy đủ tuyệt đối. |
| `divmod(a, b)` | Trả về cặp `(a // b, a % b)` cho các kiểu số phù hợp. |
| `enumerate(iterable, start=0)` | Tạo iterator các cặp `(index, value)`. |
| `eval(expression, globals=None, locals=None)` | Đánh giá **biểu thức** Python và trả kết quả; **nguy hiểm với input không tin cậy**. |
| `exec(source, globals=None, locals=None)` | Thực thi mã Python dạng chuỗi/code object; thường trả `None`; **không dùng với input không tin cậy**. |
| `filter(function, iterable)` | Iterator chỉ giữ phần tử làm `function(x)` truthy; `function=None` dùng truthiness của chính phần tử. |
| `float(x=0.0)` | Chuyển sang số thực dấu phẩy động. |
| `format(value, format_spec='')` | Trả về chuỗi định dạng theo format specification; liên quan đến `__format__`. |
| `frozenset(iterable=...)` | Tạo tập hợp bất biến không có phần tử trùng. |
| `getattr(obj, name, default=...)` | Lấy thuộc tính theo **tên chuỗi**; nếu thiếu và có default thì trả default. |
| `globals()` | Trả về dictionary namespace toàn cục hiện tại. |
| `hasattr(obj, name)` | Kiểm tra có thể lấy thuộc tính bằng tên hay không; trả `False` khi truy cập gây `AttributeError`. |
| `hash(obj)` | Lấy giá trị hash của đối tượng hashable; object mutable thông thường như `list`/`dict`/`set` không hashable. |
| `help(obj)` | Hiển thị trợ giúp, dựa trên hệ thống `pydoc`. |
| `hex(n)` | Đổi số nguyên sang chuỗi hệ thập lục phân có tiền tố `0x`. |
| `id(obj)` | Trả về định danh đối tượng; duy nhất giữa các object đang đồng thời tồn tại. Trong CPython thường liên hệ với địa chỉ bộ nhớ. |
| `input(prompt='')` | Đọc một dòng từ đầu vào chuẩn, trả về **chuỗi** (không tự chuyển thành số). |
| `int(x=0, base=10)` | Chuyển giá trị sang số nguyên; `base` dùng khi chuyển chuỗi phù hợp. |
| `isinstance(obj, classinfo)` | Kiểm tra object là instance của lớp/kiểu chỉ định (kể cả lớp con). |
| `issubclass(cls, classinfo)` | Kiểm tra quan hệ lớp con giữa các class. |
| `iter(obj)` / `iter(callable, sentinel)` | Tạo iterator từ iterable; hoặc lặp gọi callable đến khi kết quả bằng sentinel. |
| `len(obj)` | Trả về độ dài / số phần tử theo giao thức `__len__`. |
| `list(iterable=...)` | Tạo list mới từ iterable. |
| `locals()` | Trả về mapping namespace cục bộ hiện tại; chi tiết cập nhật phụ thuộc ngữ cảnh. |
| `map(function, *iterables)` | Trả về iterator áp dụng hàm lên các phần tử tương ứng; các phiên bản mới có thêm tùy chọn `strict`. |
| `max(iterable, ..., key=None, default=...)` | Lấy phần tử lớn nhất theo thứ tự so sánh hoặc `key`; có thể dùng nhiều đối số. |
| `memoryview(obj)` | Tạo view truy cập buffer nhị phân mà không cần copy toàn bộ dữ liệu; object phải hỗ trợ buffer protocol. |
| `min(iterable, ..., key=None, default=...)` | Lấy phần tử nhỏ nhất theo thứ tự so sánh hoặc `key`. |
| `next(iterator, default=...)` | Lấy phần tử kế tiếp; nếu hết và không có `default` thì `StopIteration`. |
| `object()` | Tạo instance cơ sở của kiểu `object`. |
| `oct(n)` | Đổi số nguyên sang chuỗi hệ bát phân có tiền tố `0o`. |
| `open(file, mode='r', encoding=..., ...)` | Mở file và trả về file object; nên dùng `with open(...) as f:` để bảo đảm đóng file. |
| `ord(char)` | Trả về mã Unicode của một ký tự (`ord('A') == 65`). |
| `pow(base, exp, mod=None)` | Tính lũy thừa; dạng ba tham số dùng phép lũy thừa modulo cho số nguyên phù hợp. |
| `print(*objects, sep=' ', end='\n', file=None, flush=False)` | In các đối tượng ra luồng; mặc định `stdout`; trả về `None`. |
| `property(fget=None, fset=None, fdel=None, doc=None)` | Tạo managed attribute (descriptor), thường dùng với `@property`. |
| `range(start, stop, step)` | Tạo đối tượng `range` biểu diễn dãy số nguyên, không phải list chứa sẵn toàn bộ số. |
| `repr(obj)` | Tạo biểu diễn chuỗi phục vụ debug/lập trình (thường rõ ràng hơn `str`). |
| `reversed(seq)` | Trả về reverse iterator cho đối tượng hỗ trợ giao thức đảo chiều. |
| `round(number, ndigits=None)` | Làm tròn số; với số float, trường hợp nửa chừng thường dùng quy tắc ties-to-even và chịu ảnh hưởng biểu diễn nhị phân. |
| `set(iterable=...)` | Tạo tập hợp mutable không có phần tử trùng. |
| `setattr(obj, name, value)` | Gán thuộc tính theo tên chuỗi, ví dụ `setattr(obj, 'x', 5)`. |
| `slice(start, stop, step)` | Tạo đối tượng slice, dùng được với `seq[slice(...)]`; có dạng rút gọn `slice(stop)`. |
| `sorted(iterable, key=None, reverse=False)` | Trả về **list mới** được sắp xếp; phép sắp xếp ổn định. |
| `staticmethod(func)` | Decorator tạo static method, không tự truyền `self` hoặc `cls`. |
| `str(obj='')` | Tạo biểu diễn chuỗi thân thiện với người đọc / dựng chuỗi từ dữ liệu. |
| `sum(iterable, start=0)` | Cộng dồn các giá trị; thường dùng cho số, không dùng để nối chuỗi. |
| `super()` / `super(type, obj)` | Trả về proxy để tìm phương thức/thuộc tính theo MRO, thường dùng trong kế thừa. |
| `tuple(iterable=...)` | Tạo tuple bất biến từ iterable. |
| `type(obj)` / `type(name, bases, namespace)` | Lấy kiểu của object / tạo lớp động. |
| `vars(obj=None)` | Không đối số: lấy namespace tương ứng `locals()`; có đối số: thường trả về `obj.__dict__` nếu có. |
| `zip(*iterables, strict=False)` | Tạo iterator ghép phần tử cùng vị trí; `strict=True` báo lỗi khi độ dài không bằng nhau. |
| `__import__(name, ...)` | Hàm import cấp thấp được hệ thống import sử dụng; mã ứng dụng thông thường dùng `import` hoặc `importlib`. |

**Phân biệt nhanh các khái niệm:**

- `obj.method(...)` là **phương thức** gọi trên đối tượng; `function(obj, ...)` là **hàm** được gọi độc lập. Tên phương thức không mặc nhiên là built-in function.
- `sort()` sửa list tại chỗ; `sorted()` tạo list mới. `reverse()` sửa list tại chỗ; `reversed()` tạo iterator.
- `append(iterable)` thêm **một object**, `extend(iterable)` thêm **từng phần tử**.
- `dict.get(k)` không gây `KeyError` khi thiếu khóa; `dict[k]` có thể gây `KeyError`.
- `set.remove(x)` gây `KeyError` khi thiếu phần tử; `set.discard(x)` không gây lỗi trong trường hợp này.
- `eval()` và `exec()` không phải sandbox an toàn. Không dùng chúng để chạy dữ liệu không đáng tin cậy.

**Tài liệu tham khảo chính thức:**

- [Python 3.14 — Built-in Types](https://docs.python.org/3.14/library/stdtypes.html)
- [Python 3.14 — Built-in Functions](https://docs.python.org/3.14/library/functions.html)
- [Python 3.14 — Data Structures](https://docs.python.org/3.14/tutorial/datastructures.html)

*Ghi chú:* `open()`, `print()`, `classmethod()`, `staticmethod()`, `property()` và một số built-ins khác không chỉ phục vụ bốn kiểu collection trên. Danh sách mục 5 là danh mục built-ins toàn cục, không bao gồm các hàm phải `import` từ thư viện như `math.sqrt()`, `copy.deepcopy()` hoặc `itertools.chain()`.
