# Bài tập Python – week 11


## Bài 1:

**Yêu cầu:**

Viết hàm để tính 5/0 và sử dụng try/exception để bắt lỗi.

**Gợi ý:**

- Sử dụng try/exception để bắt lỗi.

## Bài 2:

**Yêu cầu:**

Định nghĩa một class exception tùy chỉnh, nhận một thông báo là thuộc tính.

**Gợi ý:**

- Để định nghĩa một class exception tùy chỉnh, chúng ta phải định nghĩa một class kế thừa từ Exception.
- Khi chạy code trên, thông báo "Something doesn't seem right !" sẽ được in ra màn hình.

## Bài 3:

**Yêu cầu:**

Giả sử rằng chúng ta có vài địa chỉ email dạng username@companyname.com, hãy viết một chương trình để in username của địa chỉ email cụ thể. Cả username và companyname chỉ bao gồm chữ cái.

Ví dụ: Nếu cung cấp địa chỉ email abcde@viettel.com thì đầu ra sẽ là: abcde.

Trong trường hợp dữ liệu đầu vào không có sẵn, ta giả định nó được người dùng nhập vào từ giao diện điều khiển.

**Gợi ý:**

Sử dụng `\w` để kiểm tra chữ cái.
Khi chạy code trên, nó sẽ nhận email được nhập vào bởi người dùng và trả về username của email, nếu nhập vào abc@viettel.com bạn sẽ nhận được kết quả là abc.

## Bài 4:

**Yêu cầu:**

Tương tự như bài 3, nhưng lần này ta sẽ viết hàm để lấy companyname.

**Gợi ý:**

- Khi chạy code trên, nó sẽ nhận email được nhập vào bởi người dùng và trả về companyname của email, nếu nhập vào abc@viettel.com bạn sẽ nhận được kết quả là viettel.

## Bài 5:

**Yêu cầu:**

Viết một chương trình chấp nhận chuỗi từ được phân tách bằng khoảng trống và in các từ chỉ gồm chữ số.

Ví du: Nếu những từ sau đây là đầu vào của chương trình: 3 viettel.com và 2 python. Đầu ra sẽ là ['3', '2']

**Gợi ý:**

- Sử dụng `re.findall()` để tìm tất cả chuỗi con sử dụng regex (biểu thức tiêu chuẩn).

## Bài 6:

**Yêu cầu:**

In chuỗi Unicode "Hello world".

**Gợi ý:**

- Sử dụng định dạng u'string' để định nghĩa chuỗi Unicode.

## Bài 7:

**Yêu cầu:**

Viết chương trình để đọc chuỗi ASCII và chuyển đổi nó sang một chuỗi Unicode được mã hóa bằng UTF-8.

**Gợi ý:**

- Sử dụng hàm `encode()` để chuyển đổi.

## Bài 8:

**Yêu cầu:**

Viết comment đặc biệt để chỉ định file code nguồn Python ở Unicode.



## Bài 9:

**Yêu cầu:**

Viết một chương trình tính 1/2 + 2/3 + 3/4 + ... + n/(n + 1) với một n là số được nhập vào (n> 0).

Ví dụ, nếu n là số sau đây được nhập vào:

```text
5
```

Thì đầu ra phải là:

```text
3.55
```

**Gợi ý:**

- Sử dụng float() để chuyển số nguyên sang số thập phân.

## Bài 10:

**Yêu cầu:**

Viết chương trình tính: f(n)=f(n-1)+100 khi n>0 và f(0)=1, với n là số được nhập vào (n>0).

Ví dụ: Nếu n được nhập vào là 5 thì đầu ra phải là 500.

**Gợi ý:**

- Chúng ta có thể định nghĩa hàm đệ quy trong Python.

## Bài 11:

**Yêu cầu:**

Dãy Fibonacci được tính dựa trên công thức sau:

f(n)=0 nếu n=0  
f(n)=1 nếu n=1  
f(n)=f(n-1)+f(n-2) nếu n>1

Hãy viết chương trình tính giá trị của f(n) với n là số được người dùng nhập vào. Ví dụ: Nếu n được nhập vào là 7 thì đầu ra của chương trình sẽ là 13.

**Gợi ý:**

Tương tự như bài 10, ta cũng sử dụng hàm đệ quy trong Python.

## Bài 12:

**Yêu cầu:**

Dãy Fibonacci được tính dựa trên công thức sau:

- f(n)=0 nếu n=0
- f(n)=1 nếu n=1
- f(n)=f(n-1)+f(n-2) nếu n>1

Hãy viết chương trình sử dụng list comprehension để in dãy Fibonacci dưới dạng tách biệt bằng dấu ",", n được người dùng nhập vào.

Ví dụ: Nếu n được nhập vào là 7 thì đầu ra của chương trình sẽ là: 0,1,1,2,3,5,8,13

**Gợi ý:**

- Chúng ta có thể định nghĩa hàm đệ quy trong Python.
- Sử dụng list comprehension để tạo ra list từ list hiện có.
- Sử dụng string.join() để nối danh sách các chuỗi.

## Bài 13:

**Yêu cầu:**

Viết chương trình sử dụng generator để in số chẵn trong khoảng từ 0 đến n, cách nhau bởi dấu phẩy, n là số được nhập vào.

Ví dụ nếu n=10 được nhập vào thì đầu ra của chương trình là: 0,2,4,6,8,10

**Gợi ý:**

- Sử dụng yield để tạo ra giá trị kết tiếp trong generator.

## Bài 14:

**Yêu cầu:**

Viết chương trình sử dụng generator để in số chia hết cho 5 và 7 giữa 0 và n, cách nhau bằng dấu phẩy, n được người dùng nhập vào.

Ví dụ: Nếu n=100 được nhập vào thì đầu ra của chương trình là: 0,35,70.

**Gợi ý:**

Như bài 13.

## Bài 15:

**Yêu cầu:**

Viết các lệnh assert để xác minh rằng tất cả các số trong list [2,4,6,8] là chẵn.

**Gợi ý:**

- Sử dụng assert để khẳng định.

## Bài 16:

**Yêu cầu:**

Viết chương trình chấp nhận biểu thức toán học cơ bản do người dùng nhập vào từ bảng điều khiển và in kết quả ước lượng ra ngoài màn hình.

Ví dụ: Nếu chuỗi sau là đầu vào của chương trình:

```text
35 + 3
```

thì đầu ra sẽ lả:

```text
38
```

**Gợi ý:**

- Sử dụng eval() để ước lượng biểu thức

## Bài 17:

**Yêu cầu:**

Viết hàm tìm kiếm nhị phân để tìm các item trong một list đã được sắp xếp. Hàm sẽ trả lại chỉ số của phần tử được tìm thấy trong list.

**Gợi ý:**

- Sử dụng if/elif để giải quyết các điều kiện.

## Bài 18:

**Yêu cầu:**

Tạo một số thập phân ngẫu nhiên, có giá trị nằm trong khoảng từ 10 đến 100 bằng cách sử dụng module math của Python.

**Gợi ý:**

- Sử dụng random.random() để tạo float ngẫu nhiên trong [0,1].

## Bài 19:

**Yêu cầu:**

Tạo một số thập phân ngẫu nhiên, có giá trị nằm trong khoảng 5 đến 95, sử dụng module math của Python.

**Gợi ý:**

- Giống bài 18.

## Bài 20:

**Yêu cầu:**

Viết chương trình xuất ra một số chẵn ngẫu nhiên trong khoảng 0 đến 10 (bao gồm cả 0 và 10), sử dụng module random và list comprehension.

**Gợi ý:**

- Sử dụng random.choice() để tạo một phần tử ngẫu nhiên từ list.

## Bài 21:

**Yêu cầu:**

Vui lòng viết chương trình để xuất một số ngẫu nhiên, chia hết cho 5 và 7, từ 0 đến 200 (gồm cả 0 và 200), sử dụng module random và list comprehension.

**Gợi ý:**

- Giống bài 20.

## Bài 22:

**Yêu cầu:**

Vui lòng viết chương trình để tạo một list với 5 số ngẫu nhiên từ 100 đến 200.

**Gợi ý:**

- Sử dụng random.sample() để tạo list chứa các giá trị ngẫu nhiên.

## Bài 23:

**Yêu cầu:**

Viết chương trình tạo ngẫu nhiên list gồm 5 số chẵn nằm trong đoạn [100;200].

**Gợi ý:**

- Giống bài 22.

## Bài 24:

**Yêu cầu:**

Viết chương trình để tạo ngẫu nhiên một list gồm 5 số, chia hết cho 5 và 7, nằm trong đoạn [1;1000].

**Gợi ý:**

- Giống bài 22, 23.

## Bài 25:

**Yêu cầu:**

Viết chương trình để in một số nguyên ngẫu nhiên từ 7 đến 15.

**Gợi ý:**

- Sử dụng random.randrange() để lấy số nguyên ngẫu nhiên trong một phạm vi nhất định.

## Bài 26:

**Yêu cầu:**

Viết chương trình để nén và giải nén string ""hello world!hello world!hello world!hello world!".

**Gợi ý:**

- Sử dụng zlib.compress() và zlib.decompress() để nén và giải nén string.

## Bài 27:

**Yêu cầu:**

Bạn hãy viết một chương trình để in thời gian thực thi (running time of execution) phép tính "1+1" 100 lần.

**Gợi ý:**

- Sử dụng timeit() để đo thời gian chạy

## Bài 28:

**Yêu cầu:**

Viết chương trình để trộn và in list [3,6,7,8].

**Gợi ý:**

- Sử dụng shuffle() để trộn list.

## Bài 29:

**Yêu cầu:**

Viết một chương trình để tạo tất cả các câu có chủ ngữ nằm trong ["Anh","Em"], động từ nằm trong ["Chơi","Yêu"] và tân ngữ là ["Bóng đá","Xếp hình"].

**Gợi ý:**

- Sử dụng list[index] để lấy phần tử từ list.

## Bài 30:

**Yêu cầu:**

Viết chương trình in list sau khi xóa các số chẵn trong [5,6,77,45,22,12,24].

**Gợi ý:**

- Sử dụng list comprehension để xóa một loạt phần tử của list.

## Bài 31:

**Yêu cầu:**

Sử dụng list comprehension để viết chương trình in list sau khi đã loại bỏ các số chia hết cho 5 và 7 trong [12,24,35,70,88,120,155].

**Gợi ý:**

- Giống bài 30.

## Bài 32:

**Yêu cầu:**

Viết chương trình in list sau khi đã xóa số thứ 0, thứ 2, thứ 4, thứ 6 trong [12,24,35,70,88,120,155].

**Gợi ý:**

- Sử dụng list comprehension để xóa một loạt phần tử trong list.
- Sử dụng hàm enumerate() để lấy index, value của tuple.

## Bài 33:

**Yêu cầu:**

Viết chương trình tạo mảng 3D 3\*5\*8 có mỗi phần tử là 0.

**Gợi ý:**

- Sử dụng list comprehension để tạo mảng.

## Bài 34:

**Yêu cầu:**

Viết chương trình in list sau khi đã xóa số ở vị trí thứ 0, thứ 5, thứ 5 trong [12,24,35,70,88,120,155].

**Gợi ý:**

- Giống bài 32.

## Bài 35:

**Yêu cầu:**

Viết chương trình in list sau khi đã xóa giá trị 24 trong [12,24,35,24,88,120,155].

**Gợi ý:**

- Sử dụng phương thức xóa của list để xóa giá trị.

## Bài 36:

**Yêu cầu:**

Với 2 list cho trước: [1,3,6,78,35,55] và [12,24,35,24,88,120,155], viết chương trình để tạo list có phần tử là giao của 2 list đã cho.

**Gợi ý:**

Sử dụng set() và "&=" để thiết lập điểm giao.

## Bài 37:

**Yêu cầu:**

Viết chương trình in list từ list [12,24,35,24,88,120,155,88,120,155], sau khi đã xóa hết các giá trị trùng nhau.

**Gợi ý:**

- Sử dụng set() để lưu trữ các giá trị không bị trùng lặp.

## Bài 38:

**Yêu cầu:**

Định nghĩa class Nguoi và 2 class con của nó: Nam, Nu. Tất cả các class có method "getGender" có thể in "Nam" cho class Nam và "Nữ" cho class Nu.

**Gợi ý:**

- Sử dụng Subclass(Parentclass) để định nghĩa 1 class con.

## Bài 39:

**Yêu cầu:**

Viết chương trình liệt kê các ký tự theo thứ tự lần lượt từ trái sang phải của chuối ký tự và hiển thị theo hàng dọc kèm in phần dư được định nghĩa = số lần xuất hiện ký tự của chuỗi chia cho 2 tương ứng với từng ký tự, các ký tự chỉ được in 1 lần ( nếu có trùng ) 

Ví dụ:

Nếu chuỗi nhập vào là viettel.com thì đầu ra sẽ là:

```text
v,1
i,1
e,0
t,0
l,1
```

**Gợi ý:**

- Sử dụng dict để lưu trữ các cặp key/value.
- Sử dụng dict.get() để tra cứu key với giá trị mặc định.

## Bài 40:

**Yêu cầu:**

Viết chương trình nhận chuỗi đầu vào từ giao diện điều khiển và in nó theo thứ tự ngược lại.

Ví dụ nếu chuỗi nhập vào là:

```text
i love you
```

Thì kết quả đầu ra là:

```text
uoy evol i
```

**Gợi ý:**

- Sử dụng list[::-1] để lặp list theo thứ tự ngược lại.

## Bài 41:

**Yêu cầu:**

Bài tập: Quản lý bán hàng và tích điểm khách hàng
Xây dựng class Shop quản lý kho hàng, doanh thu và điểm thưởng của một khách hàng.

Cửa hàng hỗ trợ 4 lệnh:
- buy product quantity: Mua sản phẩm, giảm tồn kho và tăng doanh thu.
- refund: Hoàn tác đơn mua thành công gần nhất chưa được hoàn trả.
- restock product quantity: Nhập thêm sản phẩm.
- discount percent: Thiết lập mức giảm giá cho các đơn hàng tiếp theo.
Quy tắc:
- Không được mua quá số lượng tồn kho.
- Số lượng phải là số nguyên dương, mức giảm giá từ 0–50%.
- Cứ mỗi 100.000 đồng thanh toán, khách hàng nhận 1 điểm thưởng (làm tròn xuống theo từng đơn).
- Sau mỗi 3 đơn mua thành công liên tiếp, khách hàng được thưởng thêm 5 điểm. Lệnh lỗi hoặc lệnh khác buy sẽ reset chuỗi.
- Khi hoàn trả, phải khôi phục tồn kho, doanh thu và thu hồi toàn bộ điểm thưởng của đơn hàng đó.
- Lệnh không hợp lệ không làm thay đổi dữ liệu bán hàng.

**Gợi ý:**
Input

products = {
    "A": {"price": 100000, "stock": 10},
    "B": {"price": 200000, "stock": 5}
}

commands = [
    "buy A 2",
    "discount 10",
    "buy B 2",
    "buy A 1",
    "buy B 1",
    "refund",
    "buy A 100",
    "restock A 5"
]

output 

Step 1: Revenue=200000, Points=2
Step 2: Revenue=200000, Points=2
Step 3: Revenue=560000, Points=5
Step 4: Revenue=650000, Points=5
Step 5: Revenue=830000, Points=11
Step 6: Revenue=650000, Points=5
Step 7: ERROR - Insufficient stock
Step 8: Revenue=650000, Points=5

Final stock: A=12, B=3



## Bài 42:

**Yêu cầu:**

Viết chương trình in tất cả các hoán vị của [1,2,3].

**Gợi ý:**

- Sử dụng **itertools.permutations()** để lấy hết các hoán vị của list.

## Bài 43:

**Yêu cầu:**

Viết chương trình để giải 1 câu đố cổ của Trung Quốc: Một trang trại thỏ và gà có 35 đầu, 94 chân, hỏi số thỏ và gà là bao nhiêu?

**Gợi ý:**

- Sử dụng vòng lặp for để lặp qua tất cả các giả thuyết có thể.

## Bài 44:

**Yêu cầu:**

Viết chương trình Python tính tổng tất cả số nguyên dương và âm trong một chuỗi được cung cấp.

Chuỗi gốc: `-100#^sdfkj8902w3ir021@swf-20`

Tính tổng tất cả số nguyên âm và dương nằm trong chuỗi sau:

- Giá trị dương: 9046
- Giá trị âm: -120



## Bài 45:

**Câu hỏi:**

Một website yêu cầu người dùng nhập tên người dùng và mật khẩu để đăng ký. Viết chương trình để kiểm tra tính hợp lệ của mật khẩu mà người dùng nhập vào.

Các tiêu chí kiểm tra mật khẩu bao gồm:

1. Ít nhất 1 chữ cái nằm trong [a-z]
2. Ít nhất 1 số nằm trong [0-9]
3. Ít nhất 1 kí tự nằm trong [A-Z]
4. Ít nhất 1 ký tự nằm trong [$ # @]
5. Độ dài mật khẩu tối thiểu: 6
6. Độ dài mật khẩu tối đa: 12

Chương trình phải chấp nhận một chuỗi mật khẩu phân tách nhau bởi dấu phẩy và kiểm tra xem chúng có đáp ứng những tiêu chí trên hay không. Mật khẩu hợp lệ sẽ được in, mỗi mật khẩu cách nhau bởi dấu phẩy.

Ví dụ mật khẩu nhập vào chương trình là: `ABd1234@1,a F1#,2w3E*,2We3345`

Thì đầu ra sẽ là: `ABd1234@1`

**Gợi ý:**

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

## Bài 46:

**Câu hỏi:**

Viết chương trình sắp xếp tuple (name, age, score) theo thứ tự tăng dần, name là string, age và height là number. Tuple được nhập vào bởi người dùng. Tiêu chí sắp xếp là:

Sắp xếp theo name sau đó sắp xếp theo age, sau đó sắp xếp theo score. Ưu tiên là tên > tuổi > điểm.

Nếu đầu vào là:

```text
Tom,19,80
John,20,90
Jony,17,91
Jony,17,93
Json,21,85
```

Thì đầu ra sẽ là:

```text
[('John', '20', '90'), ('Jony', '17', '91'), ('Jony', '17', '93'), ('Json', '21', '85'), ('Tom', '19', '80')]
```

**Gợi ý:**

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

Sử dụng itemgetter để chấp nhận nhiều key sắp xếp.

## Bài 47:

**Câu hỏi:**

Xác định một class với generator có thể lặp lại các số nằm trong khoảng 0 và n, và chia hết cho 7.

**Gợi ý:**

Sử dụng yield.

## Bài 48:

**Câu hỏi:**

Một Robot di chuyển trong mặt phẳng bắt đầu từ điểm đầu tiên (0,0). Robot có thể di chuyển theo hướng UP, DOWN, LEFT và RIGHT với những bước nhất định. Dấu di chuyển của robot được đánh hiển thị như sau:

```text
UP 5
DOWN 3
LEFT 3
RIGHT 3
```

Các con số sau phía sau hướng di chuyển chính là số bước đi. Hãy viết chương trình để tính toán khoảng cách từ vị trí hiện tại đến vị trí đầu tiên, sau khi robot đã di chuyển một quãng đường. Nếu khoảng cách là một số thập phân chỉ cần in só nguyên gần nhất.

Ví dụ: Nếu tuple sau đây là input của chương trình:

```text
UP 5
DOWN 3
LEFT 3
RIGHT 2
```

thì đầu ra sẽ là 2.

**Gợi ý:**

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

## Bài 49:

**Câu hỏi:**

Viết chương trình tính tần suất các từ từ input. Output được xuất ra sau khi đã sắp xếp theo bảng chữ cái.

Giả sử input là: `New to Python or choosing between Python 2 and Python 3? Read Python 2 or Python 3.`

Thì output phải là:

```text
2:2
3.:1
3?:1
New:1
Python:5
Read:1
and:1
between:1
choosing:1
or:2
to:1
```

**Gợi ý:**

Trong trường hợp dữ liệu đầu vào được cung cấp cho câu hỏi, nó phải được giả định là một input được nhập từ giao diện điều khiển.

## bài 50 
Viết 1 class biểu diễn  instance method, class method, static method


## Bài 51
**Đề bài**
Cho một robot di chuyển trên mặt phẳng tọa độ Oxy, xuất phát tại (0, 0) với năng lượng ban đầu là E.

Robot có thể thực hiện các lệnh sau:
Lệnh	Chức năng	Năng lượng tiêu hao
up	Tăng y lên 1	1
down	Giảm y xuống 1	1
left	Giảm x xuống 1	1
right	Tăng x lên 1	1
jump	Tăng cả x và y lên 2	3
charge	Tăng năng lượng thêm 5	0

Robot không được thực hiện một lệnh di chuyển nếu:
- Không đủ năng lượng.
- Tọa độ đích đã từng được ghé thăm.
- Tọa độ đích nằm ngoài phạm vi [-5, 5] trên một trong hai trục.
Nếu lệnh không hợp lệ, robot giữ nguyên vị trí và năng lượng.

Ngoài ra, sau mỗi 3 lần di chuyển thành công liên tiếp, robot được thưởng thêm 2 năng lượng. Một lệnh thất bại hoặc lệnh charge sẽ làm mất chuỗi liên tiếp.

Input 
E = 5

commands = [
    "up", "right", "up",
    "down", "jump", "charge",
    "left", "fly", "down",
    "right", "jump"
]

Yêu cầu kỹ thuật bắt buộc
Kỹ thuật	Yêu cầu
@staticmethod	Kiểm tra tọa độ có nằm trong phạm vi hợp lệ không
@decorator	Kiểm tra năng lượng và tọa độ đích trước khi thực hiện lệnh di chuyển
getattr()	Tìm phương thức tương ứng với tên lệnh
callable()	Kiểm tra lệnh có thể thực thi không
enumerate()	Đánh số thứ tự từng lệnh
Closure	Tạo hàm quản lý chuỗi di chuyển thành công
nonlocal	Cập nhật bộ đếm bên trong closure
Generator	Trả về trạng thái robot sau mỗi lệnh
yield	Sinh kết quả từng bước thay vì lưu toàn bộ kết quả

Không được sử dụng if...elif để lựa chọn từng lệnh di chuyển. Chỉ cho phép gọi động sáu lệnh đã định nghĩa.

kết quả mong muốn 

![alt text](image.png)


| Bước | Lệnh | Vị trí | Năng lượng | Trạng thái |
| ---: | :--- | :--- | ---: | :--- |
| 1 | up | (0, 1) | 4 | SUCCESS |
| 2 | right | (1, 1) | 3 | SUCCESS |
| 3 | up | (1, 2) | 4 | BONUS |
| 4 | down | (1, 2) | 4 | VISITED |
| 5 | jump | (3, 4) | 1 | SUCCESS |
| 6 | charge | (3, 4) | 6 | CHARGED |
| 7 | left | (2, 4) | 5 | SUCCESS |
| 8 | fly | (2, 4) | 5 | INVALID |
| 9 | down | (2, 3) | 4 | SUCCESS |
| 10 | right | (3, 3) | 3 | SUCCESS |
| 11 | jump | (5, 5) | 2 | BONUS |









