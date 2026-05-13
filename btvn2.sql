DROP DATABASE  btvn2;
CREATE DATABASE btvn2;
USE btvn2;
-- Bảng bệnh nhân
CREATE TABLE Patient(
	Pat_id char(5) primary key not null,
    pat_name varchar(100) not null,
    pat_dob date not null  ,
    phone char(10) unique not null,
    address text
);
-- Bảng bác sĩ
CREATE TABLE Doctor(
	doc_id char(5) primary key  not null,
    doc_name varchar(100) not null,
    doc_specialty varchar(100) not null,
    doc_experience int,
    doc_status bit default 1
);
-- Bảng phiếu khám bệnh
CREATE TABLE Appointment(
	app_id char(5) primary key not null,
    pat_id char(5),
    foreign key (pat_id) references Patient(pat_id),
    doc_id char(5),
    foreign key (doc_id) references Doctor(doc_id),
    app_date date not null,
    app_cost decimal(10,2) not null,
    app_status enum('Completed' , 'Pending' ,'Cancelled')
);
-- Bảng đơn thuốc
CREATE TABLE Prescription(
	pres_id int primary key auto_increment not null,
	app_id char(5) unique,
    foreign key (app_id) references Appointment(app_id),
    pres_medicine_details varchar(150),
    pres_total_meds_cost decimal(10,3)
);
-- II:các dữ liệu:
INSERT INTO Patient(pat_id , pat_name , pat_dob , phone , address)
VALUE ('BN001' , 'Nguyễn Thị hà' , '2000-05-15' , '0901111222' , 'Hà Nội'),
	('BN002' , 'Trần Thu Bình' , '1998-08-20' , '0912222333' , 'Hải Phòng'),
    ('BN003' , 'Lê Văn Chiến' , '1999-07-26' , '0983333444' , 'Hà Nội'),
    ('BN004' , 'Nguyễn Xuân Bách' , '1998-03-31' , '0964444555' , 'Đà Nẵng'),
    ('BN005' , 'Trần Minh Cường' , '1995-02-19' , '0975555666' , 'Hà Nội');
INSERT INTO Doctor(doc_id , doc_name ,doc_specialty ,doc_experience ,doc_status )
VALUE ('BS001' , 'Nguyễn Lâm Việt' , 'Tim mạch' , 18 , 1),
	('BS002' , 'Trần Ngọc Lương' , 'Tim mạch' , 18 , 1),
    ('BS003' , 'Nguyễn Chấn Hùng' , 'Tim mạch' , 18 , 1),
    ('BS004' , 'Nguyễn Văn Liệu' , 'Tim mạch' , 18 , 1),
    ('BS005' , 'Nguyễn Viết Tiến' , 'Tim mạch' , 18 , 1);
INSERT INTO Appointment(app_id , pat_id , doc_id , app_date , app_cost , app_status)
VALUE ('PK001' , 'BN001' , 'BS001' , '2026-05-13' , 500000 , 'Completed'),
	('PK002' , 'BN002' , 'BS002' , '2026-04-16' , 300000 , 'Completed'),
    ('PK003' , 'BN001' , 'BS003' , '2026-03-29' , 700000 , 'Completed'),
    ('PK004' , 'BN003' , 'BS001' , '2026-05-13' , 400000 , 'Pending'),
    ('PK005' , 'BN004' , 'BS004' , '2026-04-12' , 200000 , 'Cancelled'),
    ('PK006' , 'BN002' , 'BS002' , '2026-05-08' , 300000 , 'Completed');
INSERT INTO Prescription(pres_id , app_id ,  pres_medicine_details , pres_total_meds_cost)
VALUE ( 1, 'PK001' , 'Aspirin, Beta-blocker' , 1500000),
	( 2, 'PK002' , 'Vitamin C, Paracetamol' , 130000),
    ( 3, 'PK003' , 'Neurobion, Ginkgo Biloba' , 3500000);
-- Cập nhật
-- 1.1 : Do cập nhật thiết bị y tế mới, phòng tài chính yêu cầu bạn tăng chi phí khám bệnh
-- lên thêm 50,000 VNĐ cho các phiếu khám bệnh của các bác sỹ thuộc chuyên khoa Tim mạch. 
UPDATE Appointment a
JOIN Doctor d ON a.doc_id = d.doc_id
SET a.app_cost = a.app_cost + 50000
WHERE d.doc_specialty = 'Tim mạch';
-- 1.2: Bác sỹ Nguyễn Lân Việt chính thức nghỉ việc, chuyên viên nhân sự yêu cầu bạn
-- xóa bác sỹ này khỏi hệ thống.
-- Xóa đơn thuốc của các lịch khám thuộc bác sĩ BS001
/*
Nếu không xóa được giải thích ngắn gọn tại sao hệ quản trị CSDL lại ngăn?
-Nếu bác sĩ Nguyễn Lân Việt đang được tham chiếu trong bảng Appointment bởi khóa ngoại (FOREIGN KEY) thì khi xóa sẽ bị lỗi.
cho nên ta phải xóa dữ liệu liên quan trước 
*/
DELETE FROM Prescription
WHERE app_id IN
(
    SELECT app_id
    FROM Appointment
    WHERE doc_id = 'BS001'
);
-- Xóa các lịch khám của bác sĩ
DELETE FROM Appointment
WHERE doc_id = 'BS001';
-- Xóa bác sĩ
DELETE FROM Doctor
WHERE doc_id = 'BS001';
-- 3.1:Lấy các phiếu khám đã hoàn thành
SELECT app_id , pat_id , doc_id , app_date , app_cost , app_status
FROM Appointment 
WHERE app_status = 'Completed'
ORDER BY app_date DESC;
-- 3.2:Tìm bệnh nhân ở Hà Nội có số điện thoại bắt đầu bằng 090
SELECT pat_id , pat_name , pat_dob , phone , address
FROM Patient
Where address = 'Hà Nội' AND phone like '090%';
-- 3.3: Hiển thị 3 bệnh nhân tiếp theo trên tivi
SELECT pat_id , pat_name , pat_dob , phone , address
FROM Patient
LIMIT 3 OFFSET 2;

-- 4.1 : Xuất hóa đơn thanh toán viện phí
SELECT p.pat_id , p.pat_name , d.doc_name , (a.app_cost + IFNULL(pr.pres_total_meds_cost,0)) AS total_payment -- IFNULL thay giá trị null bằng giá trị 0
FROM Appointment a
INNER JOIN Patient p ON a.pat_id = p.pat_id
INNER JOIN Doctor d ON a.doc_id = d.doc_id
LEFT JOIN Prescription pr ON a.app_id = pr.app_id;
-- 4.2 : KPI & thưởng doanh thu bác sĩ
SELECT d.doc_id , d.doc_name , COUNT(a.app_id) AS total_visits, SUM(a.app_cost + IFNULL(pr.pres_total_meds_cost,0)) AS total_revenue
FROM Doctor d
INNER JOIN Appointment a ON d.doc_id = a.doc_id
LEFT JOIN Prescription pr on a.app_id = pr.app_id
GROUP BY d.doc_id , d.doc_name
HAVING COUNT(a.app_id) >= 2;
-- 4.3 : QA kiểm tra bác sĩ khám xong nhưng không kê đơn
SELECT a.app_id, a.pat_id, a.app_date
FROM Appointment a
LEFT JOIN Prescription pr ON a.app_id = pr.app_id
WHERE a.app_status = 'Completed' AND pr.pres_id IS null;

-- 5.1: Phân công cố vấn y khoa
SELECT doc_id,
       doc_name,
       doc_experience_years
FROM Doctor
WHERE doc_experience_years >
(
    SELECT AVG(doc_experience_years)
    FROM Doctor
);
/*
Subquery tính kinh nghiệm trung bình
AVG() tính trung bình số năm kinh nghiệm.
WHERE Chỉ lấy bác sĩ có kinh nghiệm lớn hơn trung bình.
*/
-- 5.2: Chăm sóc khách hàng
SELECT DISTINCT p.pat_id,
       p.pat_name,
       p.phone
FROM Patient p
INNER JOIN Appointment a
ON p.pat_id = a.pat_id
WHERE a.app_status = 'Pending';
-- 5.3: Kiểm toán tài chính
SELECT p.pat_name,
       d.doc_name,
       a.app_date,
       a.app_cost
FROM Appointment a
INNER JOIN Patient p
ON a.pat_id = p.pat_id
INNER JOIN Doctor d
ON a.doc_id = d.doc_id
WHERE a.app_cost =
(
    SELECT MAX(app_cost)
    FROM Appointment
);
/*
Tìm chi phí khám lớn nhất.
Lấy phiếu khám có chi phí bằng mức cao nhất. WHERE
*/
-- 5.4: Nhận diện bệnh nhân VIP
SELECT pat_id,
       pat_name,
       phone,
       address
FROM Patient
WHERE pat_id IN
(
    SELECT a.pat_id
    FROM Appointment a
    GROUP BY a.pat_id
    HAVING SUM(a.app_cost) =
    (
        SELECT MAX(total_cost)
        FROM
        (
            SELECT SUM(app_cost) AS total_cost
            FROM Appointment
            GROUP BY pat_id
        ) AS temp
    )
);
/*
Tính tổng tiền từng bệnh nhân
Tìm tổng tiền lớn nhất.
Lấy bệnh nhân có tổng chi phí cao nhất.
Lấy thông tin chi tiết của các bệnh nhân VIP.
*/