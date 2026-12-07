/// Trạng thái một viên thuốc trên màn kết quả (design-system mục 5).
/// Chỉ để hiển thị; việc cho phép "Tôi đã uống" chỉ dựa vào
/// `status == "green"` của cả lượt kiểm (BR-01), không dựa vào enum này.
enum PillStatus { green, yellow, red }
