# Bài tập Python week8 


### Bài 1:

<u>Câu hỏi:</u>

Viết chương trình tìm tất cả các số chia hết cho 7 nhưng không phải bội số của 5, nằm trong đoạn 2000 và 3200 (tính cả 2000 và 3200). Các số thu được sẽ được in thành chuỗi trên một dòng, cách nhau bằng dấu phẩy.

<u>Gợi ý:</u>

Để giải quyết bài toán này, bạn có thể sử dụng vòng lặp for để duyệt qua tất cả các số trong đoạn từ 2000 đến 3200. Sau đó, bạn sử dụng câu lệnh if để kiểm tra xem mỗi số có chia hết cho 7 không và không phải là bội số của 5 không. Nếu đúng, thì in số đó ra màn hình.

### Bài 2:

<u>Câu hỏi:</u>

Viết một chương trình có thể tính giai thừa của một số cho trước. Kết quả được in thành chuỗi trên một dòng, phân tách bởi dấu phẩy. Ví dụ, số cho trước là 8 thì kết quả đầu ra phải là 40320.

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được cung cấp, bạn hãy chọn cách để người dùng nhập số vào.

### Bài 3:

<u>Câu hỏi:</u>

Với số nguyên n nhất định, hãy viết chương trình để tạo ra một dictionary chứa (i, i*i) như là số nguyên từ 1 đến n (bao gồm cả 1 và n) sau đó in ra dictionary này.

Ví dụ: Giả sử số n là 8 thì đầu ra sẽ là: {1: 1, 2: 4, 3: 9, 4: 16, 5: 25, 6: 36, 7: 49, 8: 64}.

<u>Gợi ý:</u>

- Viết lệnh yêu cầu nhập số nguyên n.

### Bài 4:

<u>Câu hỏi:</u>

Viết chương trình chấp nhận một chuỗi số, phân tách bằng dấu phẩy từ giao diện điều khiển, tạo ra một danh sách và một tuple chứa mọi số.

Ví dụ: Đầu vào được cung cấp là 34,67,55,33,12,98 thì đầu ra là:

['34', '67', '55', '33', '12', '98']<br>('34', '67', '55', '33', '12', '98')

<u>Gợi ý:</u>

- Viết lệnh yêu cầu nhập vào các giá trị sau đó dùng quy tắc chuyển đổi kiểu dữ liệu để hoàn tất.

### Bài 5:

<u>Câu hỏi:</u>

Định nghĩa một class có ít nhất 2 method:

- getString: để nhận một chuỗi do người dùng nhập vào từ giao diện điều khiển.
- printString: in chuỗi vừa nhập sang chữ hoa.

Thêm vào các hàm kiểm tra đơn giản để kiểm tra method của class.

Ví dụ: Chuỗi nhập vào là semiconductor.com thì đầu ra phải là: semiconductor.COM

<u>Gợi ý:</u>

- Sử dụng \_\_init\_\_ để xây dựng các tham số.

### Bài 6:

<u>Câu hỏi:</u>

Viết một method tính giá trị bình phương của một số.

<u>Gợi ý:</u>

- Sử dụng toán tử \*\*.

### Bài 7:

<u>Câu hỏi:</u>

Python có nhiều hàm được tích hợp sẵn, nếu không biết cách sử dụng nó, bạn có thể đọc tài liệu trực tuyến hoặc tìm vài cuốn sách. Nhưng Python cũng có sẵn tài liệu về hàm cho mọi hàm tích hợp trong Python. Yêu cầu của bài tập này là viết một chương trình để in tài liệu về một số hàm Python được tích hợp sẵn như abs(), int(), input() và thêm tài liệu cho hàm bạn tự định nghĩa.

<u>Gợi ý:</u>

- Sử dụng \_\_doc\_\_

### Bài 8:

<u>Câu hỏi:</u>

Định nghĩa một lớp gồm có tham số lớp và có cùng tham số instance

<u>Gợi ý:</u>

- Khi định nghĩa tham số instance, cần thêm nó vào \_\_init\_\_
- Bạn có thể khởi tạo một đối tượng với tham số bắt đầu hoặc thiết lập giá trị sau đó.

### Bài 9:

<u>Câu hỏi:</u> Tính tuổi dựa trên ngày tháng năm sinh nhập vào.

Ví dụ: Nhập vào ngày tháng năm sinh dạng y/m/d, hãy tính tuổi của người này.

<u>Gợi ý:</u> Sử dụng module datetime. Sử dụng datetime, chúng ta có thể tìm tuổi bằng cách trừ năm sinh cho năm hiện tại.

### Bài 10:

Viết chương trình nhập: số giờ làm mỗi tuần, thù lao trên mỗi giờ làm tiêu chuẩn, từ đó tính ra số tiền thực lĩnh của nhân viên. Biết rằng: số giờ tiêu chuẩn mỗi tuần là 44 giờ, và mỗi giờ vượt chuẩn được trả gấp rưỡi so với giờ làm chuẩn.



### Bài 11:

<u>Câu hỏi:</u>

Viết chương trình và in giá trị theo công thức cho trước: Q = √([(2 \* C \* D)/H]) (bằng chữ: Q bằng căn bậc hai của [(2 nhân C nhân D) chia H]. Với giá trị cố định của C là 50, H là 30. D là dãy giá trị tùy biến, được nhập vào từ giao diện người dùng, các giá trị của D được phân cách bằng dấu phẩy.

Ví dụ: Giả sử chuỗi giá trị của D nhập vào là 100,150,180 thì đầu ra sẽ là 18,22,24.

<u>Gợi ý:</u>

- Nếu đầu ra nhận được là một số dạng thập phân, bạn cần làm tròn thành giá trị gần nhất, ví dụ 26.0 sẽ được in là 26.
- Trong trường hợp dữ liệu đầu vào được cung cấp cho câu hỏi, nó được giả định là đầu vào do người dùng nhập từ giao diện điều khiển.

### Bài 12:

<u>Câu hỏi:</u>

Viết một chương trình có 2 chữ số, X, Y nhận giá trị từ đầu vào và tạo ra một mảng 2 chiều. Giá trị phần tử trong hàng thứ i và cột thứ j của mảng phải là i\*j.

Lưu ý: i=0,1,...,X-1; j=0,1,...,Y-1.

Ví dụ: Giá trị X, Y nhập vào là 3,5 thì đầu ra là: [[0, 0, 0, 0, 0], [0, 1, 2, 3, 4], [0, 2, 4, 6, 8]]

<u>Gợi ý:</u>

- Viết lệnh để nhận giá trị X, Y từ giao diện điều khiển do người dùng nhập vào.

### Bài 13:

<u>Câu hỏi:</u>

Viết một chương trình chấp nhận chuỗi từ do người dùng nhập vào, phân tách nhau bởi dấu phẩy và in những từ đó thành chuỗi theo thứ tự bảng chữ cái, phân tách nhau bằng dấu phẩy.

Giả sử đầu vào được nhập là: without,hello,bag,world, thì đầu ra sẽ là: bag,hello,without,world.

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 14:

<u>Câu hỏi:</u>

Viết một chương trình chấp nhận chuỗi là các dòng được nhập vào, chuyển các dòng này thành chữ in hoa và in ra màn hình. Giả sử đầu vào là:

*Hello world*<br>*Practice makes perfect*

Thì đầu ra sẽ là:

*HELLO WORLD*<br>*PRACTICE MAKES PERFECT*

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 15:

<u>Câu hỏi:</u>

Viết một chương trình chấp nhận đầu vào là một chuỗi các từ tách biệt bởi khoảng trắng, loại bỏ các từ trùng lặp, sắp xếp theo thứ tự bảng chữ cái, rồi in chúng.

Giả sử đầu vào là: hello world and practice makes perfect and hello world again

Thì đầu ra là: again and hello makes perfect practice world

<u>Gợi ý:</u>

- Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.
- Sử dụng set để loại bỏ dữ liệu trùng lặp tự động và dùng sorted() để sắp xếp dữ liệu.

### Bài 16:

<u>Câu hỏi:</u>

Viết một chương trình chấp nhận đầu vào là chuỗi các số nhị phân 4 chữ số, phân tách bởi dấu phẩy, kiểm tra xem chúng có chia hết cho 5 không. Sau đó in các số chia hết cho 5 thành dãy phân tách bởi dấu phẩy.

Ví dụ đầu vào là: 0100,0011,1010,1001

Đầu ra sẽ là: 1010

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 17:

<u>Câu hỏi:</u>

Viết một chương trình tìm tất cả các số trong đoạn 1000 và 3000 (tính cả 2 số này) sao cho tất cả các chữ số trong số đó là số chẵn. In các số tìm được thành chuỗi cách nhau bởi dấu phẩy, trên một dòng.

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 18:

<u>Câu hỏi:</u>

Viết một chương trình chấp nhận đầu vào là một câu, đếm số chữ cái và chữ số trong câu đó. Giả sử đầu vào sau được cấp cho chương trình: *hello world! 123*

Thì đầu ra sẽ là:

Số chữ cái là: 10<br>Số chữ số là: 3

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 19:

<u>Câu hỏi:</u>

Viết một chương trình chấp nhận đầu vào là một câu, đếm chữ hoa, chữ thường.

Giả sử đầu vào là: Quản Trị Mạng

Thì đầu ra là:

- Chữ hoa: 3
- Chữ thường: 8

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 20:

<u>Câu hỏi:</u>

Viết một chương trình tính giá trị của a+aa+aaa+aaaa với a là số được nhập vào bởi người dùng.

Giả sử a được nhập vào là 1 thì đầu ra sẽ là: 1234

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 21:

<u>Câu hỏi:</u>

Sử dụng một danh sách để lọc các số lẻ từ danh sách được người dùng nhập vào.

Giả sử đầu vào là: 1,2,3,4,5,6,7,8,9 thì đầu ra phải là: 1,3,5,7,9

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 22:

<u>Câu hỏi:</u>

Viết chương trình tính số tiền thực của một tài khoản ngân hàng dựa trên nhật ký giao dịch được nhập vào từ giao diện điều khiển.

Định dạng nhật ký được hiển thị như sau:

```
D 100
W 200
```

(D là tiền gửi, W là tiền rút ra).

Giả sử đầu vào được cung cấp là:

- D 300
- D 300
- W 200
- D 100

Thì đầu ra sẽ là: 500

<u>Gợi ý:</u>

Trong trường hợp dữ liệu đầu vào được nhập vào chương trình nó nên được giả định là dữ liệu được người dùng nhập vào từ giao diện điều khiển.

### Bài 23:

Viết chương trình Python nhập một dãy số nguyên, sau đó kiểm tra xem nó có khả đối xứng không? Nếu có, hãy biến đổi nó để được một dãy đối xứng.

<u>Gợi ý:</u>

- Bạn có thể dùng hàm **kiem_tra_doi_xung** để kiểm tra tính đối xứng của dãy số bằng cách so sánh dãy số ban đầu với dãy số đảo ngược. Nếu chúng bằng nhau, dãy số là đối xứng.
- Nếu dãy số chưa đối xứng, hãy thử dùng hàm **sx_doi_xung** để biến đổi dãy số thành dãy số đối xứng: bằng cách điều chỉnh giá trị của một phần tử ở một vị trí sao cho nó khớp với phần tử đối xứng của nó.
