
delimiter //

create trigger PreventStatusRevert
before update on Appointments
for each row
begin
    -- dùng new.status làm cho mọi cập nhật sang Completed đều bị chặn

    if new.status = 'Completed' then
        signal sqlstate '45000'
        set message_text = 'Loi: Khong duoc phep thao tac tren lich kham nay!';
    end if;

end //

delimiter ;

-- cập nhật lịch khám từ Pending sang Completed
-- hệ thống báo lỗi dù đây là thao tác hợp lệ

update Appointments
set status = 'Completed'
where appointment_id = 104;

-- giải thích:
-- phải dùng old.status vì cần kiểm tra trạng thái cũ đang tồn tại trong database
-- nếu lịch khám trước đó đã là Completed thì mới chặn update
-- dùng new.status sẽ làm hệ thống chặn luôn cả thao tác cập nhật hợp lệ sang Completed

drop trigger if exists PreventStatusRevert;

delimiter //

create trigger PreventStatusRevert
before update on Appointments
for each row
begin

    -- nếu trạng thái cũ đã là Completed
    -- thì không cho phép chỉnh sửa nữa

    if old.status = 'Completed' then

        signal sqlstate '45000'
        set message_text = 'Loi: Khong duoc phep cap nhat lich kham da Completed';

    end if;

end //

delimiter ;

-- test 1:
-- cập nhật Pending -> Completed
-- kết quả mong muốn: thành công

update Appointments
set status = 'Completed'
where appointment_id = 104;

-- test 2:
-- thử cập nhật lại lịch đã Completed
-- kết quả mong muốn: báo lỗi

update Appointments
set status = 'Cancelled'
where appointment_id = 104;

select * from Appointments;