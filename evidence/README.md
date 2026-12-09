# Từ tài khoản domain đến lần gửi thư nội bộ

Hai báo cáo ghi lại hai giai đoạn của cùng môi trường Windows. Báo cáo Active Directory bắt đầu với danh tính và quyền truy cập của người dùng. Báo cáo Windows Services dùng lại domain đó để cung cấp DNS, lưu trữ dùng chung và Exchange. Các ảnh dưới đây được trích từ lần thực hành của nhóm.

## 1. Một tài khoản có xuất hiện trên cả hai DC?

DC1 tạo forest `group9.local`, tên NetBIOS là `UIT`. Sau khi DC2 được nâng cấp thành domain controller bổ sung, nhóm tạo tài khoản ở một DC rồi truy vấn trên DC còn lại. Đây là phép kiểm tra cụ thể hơn việc chỉ đếm số máy chủ.

**Ảnh 1 · Forest.** Kết quả `Get-ADForest` cho thấy root domain và các global catalog. Nguồn: Active Directory, hình 1.3.1.

![Thông tin forest group9.local](images/01-forest.png)

**Ảnh 2 · Hai DC.** Danh sách hiển thị DC1 và DC2 cùng địa chỉ của từng máy. Nguồn: Active Directory, hình 2.2.3.

![Danh sách domain controller](images/02-controllers.png)

**Ảnh 3 · Tài khoản đã sao chép.** Báo cáo ghi nhận u21 và u22 được tạo trên DC2. Truy vấn trên DC1 tìm thấy cả hai đối tượng trong domain. Nguồn: Active Directory, hình 2.2.6.

![Kết quả truy vấn hai tài khoản trên DC1](images/03-replicated-users.png)

## 2. Người dùng nhận được quyền và dữ liệu gì sau khi đăng nhập?

Nhóm phân quyền thư mục, liên kết chính sách với domain và cấp ổ đĩa cá nhân. Máy khách là nơi kiểm tra những cấu hình này có tác dụng thế nào với người dùng.

**Ảnh 4 · Quyền thư mục.** Trong ACL, nhóm Users có quyền đọc, liệt kê và thực thi. Ô Write để trống. Đây là quyền của mục Users đang chọn. Nguồn: Active Directory, hình 2.3.2.

![Thuộc tính bảo mật của thư mục](images/04-share-access.png)

**Ảnh 5 · Phạm vi GPO.** Kết quả liên kết GPO ảnh nền cho thấy đích áp dụng là domain. Muốn xác minh máy khách đã nhận chính sách, kiểm tra thêm bằng `gpresult /r` trong phiên đăng nhập. Nguồn: Active Directory, hình 3.3.

![GPO ảnh nền được liên kết với domain](images/05-group-policy.png)

**Ảnh 6 · Home folder.** File Explorer trên máy khách hiển thị ổ mạng Z: trỏ tới thư mục của tài khoản đang đăng nhập. Nguồn: Active Directory, hình 4.3.

![Ổ Z trên máy khách](images/06-home-drive.png)

**Ảnh 7 · Roaming profile.** Sau khi đăng nhập ở máy khách thứ hai, nhóm ghi nhận các mục thử nghiệm xuất hiện trên Desktop. Home folder cấp một đường dẫn lưu trữ cá nhân, còn phép thử này theo dõi dữ liệu Desktop qua hai phiên đăng nhập. Nguồn: Active Directory, hình 5.3.

![Các mục thử nghiệm trên Desktop](images/07-roaming-profile.png)

## 3. Từ tên dịch vụ đến nơi lưu tệp

Sang giai đoạn Windows Services, máy khách dùng DNS nội bộ để tìm dịch vụ. Hai máy chủ tệp dùng iSCSI để tiếp cận cùng vùng lưu trữ, sau đó Windows Failover Clustering quản lý vai trò phục vụ tệp.

**Ảnh 8 · Phân giải DNS.** Client truy vấn DNS `10.0.0.5`, thử tên domain, địa chỉ IP và alias `www`. Kết quả cho thấy tên và alias mà client thực sự nhận được. Nguồn: Windows Services, mục DNS d, hình 3.1.

![Các truy vấn nslookup ở máy khách](images/08-dns-query.png)

**Ảnh 9 · iSCSI.** Nhóm bật dịch vụ initiator, khai báo portal và yêu cầu kết nối persistent. Target trên DC cung cấp virtual disk 10 GB cho hai node. Ảnh ghi lại các lệnh kết nối. Nguồn: Windows Services, hình 2.2.1.

![Kết nối tới iSCSI target](images/09-iscsi-session.png)

**Ảnh 10 · Tạo cụm.** `New-Cluster` trả về tên FileCluster kèm cảnh báo khi tạo. Địa chỉ quản trị cụm là `10.0.0.30`. Nguồn: Windows Services, hình 2.3.2.

![Kết quả tạo FileCluster](images/10-cluster-create.png)

**Ảnh 11 · Thêm node.** ClusSvc đang chạy, ser01 hiển thị Up và lệnh cuối yêu cầu thêm ser02. Để xem trạng thái cả hai node sau bước này, chạy lại `Get-ClusterNode`. Nguồn: Windows Services, hình 2.3.3.

![Trạng thái dịch vụ cụm và thao tác thêm ser02](images/11-cluster-nodes.png)

**Ảnh 12 · Truy cập từ client.** `TcpTestSucceeded: True` cho thấy cổng SMB 445 ở IP dịch vụ `10.0.0.31` có thể truy cập được. Ở phép thử chuyển node kế tiếp, báo cáo ghi nhận client đọc lại được `test.txt` và ghi thêm `test2.txt` sau khi tắt ser01. Ảnh bên dưới chỉ ghi lại kết nối TCP; kết quả đọc/ghi nằm trong phần mô tả demo của báo cáo. Nguồn: Windows Services, hình 2.3.4 và mục 2d.

![Client kiểm tra kết nối SMB](images/12-client-connectivity.png)

## 4. Từ bản ghi MX đến hộp thư người nhận

Exchange dùng tài khoản domain và DNS nội bộ. Sau khi cấu hình tên máy nhận mail, nhóm gửi một thư thông thường rồi thử một thư vi phạm chính sách để so sánh kết quả.

**Ảnh 13 · Định tuyến.** Bản ghi MX của `group9.local` trỏ tới `mail.group9.local` với priority 10. Nguồn: Windows Services, phần mail, hình 2.2.

![Cấu hình MX nội bộ](images/13-mail-routing.png)

**Ảnh 14 · Thư đến.** Hộp thư Student 2 hiển thị thư có tiêu đề OUTLOOK TESTING từ Student 1. Đây là kết quả kiểm tra gửi nhận nội bộ qua Outlook. Nguồn: Windows Services, phần mail, hình 4.3.

![Nội dung thư thử nghiệm nhận được](images/14-mail-received.png)

**Ảnh 15 · Thư bị chặn.** Khi nhóm thử quy tắc lọc từ khóa, Outlook trả về thông báo giao thư thất bại do mail flow rule. Báo cáo cũng mô tả các phép thử giới hạn tệp đính kèm 1 MB và duyệt thư chứa ZIP có mật khẩu. Nguồn: Windows Services, phần mail, hình 5.9.

![Thông báo từ chối thư do chính sách](images/15-mail-policy.png)

## Đối chiếu bằng PowerShell

Các script trong [scripts](../scripts/) được biên soạn theo hai báo cáo. Trên môi trường mới, chạy `New-LabForest.ps1` ở DC1 và `Add-LabDomainController.ps1` ở DC2 để triển khai AD DS. Trên môi trường đã dựng, dùng `Get-DomainEvidence.ps1` ở DC, `Get-ClientEvidence.ps1` ở client, `Get-StorageEvidence.ps1` ở node cụm và `Get-MailEvidence.ps1` trong Exchange Management Shell. Các script kiểm tra đọc trạng thái tại thời điểm chạy; ảnh phía trên là kết quả gốc trong báo cáo.
