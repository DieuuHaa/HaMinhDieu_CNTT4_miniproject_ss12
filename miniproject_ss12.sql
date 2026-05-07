create database social_network;
use social_network;

create table users (
    user_id int auto_increment primary key,
    username varchar(50) not null unique,
    password varchar(255) not null,
    email varchar(100) not null unique,
    created_at datetime default current_timestamp
);

create table posts (
    post_id int auto_increment primary key,
    user_id int not null,
    content text not null,
    created_at datetime default current_timestamp,
    is_deleted boolean default false,
    constraint fk_posts_user
        foreign key (user_id)
        references users(user_id)
        on delete cascade
);

create table comments (
    comment_id int auto_increment primary key,
    post_id int not null,
    user_id int not null,
    content text not null,
    created_at datetime default current_timestamp,
    constraint fk_comments_post
        foreign key (post_id)
        references posts(post_id)
        on delete cascade,
    constraint fk_comments_user
        foreign key (user_id)
        references users(user_id)
        on delete cascade
);

create table likes (
    user_id int not null,
    post_id int not null,
    primary key (user_id, post_id),
    constraint fk_likes_user
        foreign key (user_id)
        references users(user_id)
        on delete cascade,
    constraint fk_likes_post
        foreign key (post_id)
        references posts(post_id)
        on delete cascade
);

create table friends (
    user_id int not null,
    friend_id int not null,
    `status` varchar(20) not null,
    primary key (user_id, friend_id),
    constraint chk_friends_status check (status in ('pending', 'accepted')),
    constraint chk_no_self_friend check (user_id <> friend_id),
    constraint fk_friends_user
	foreign key (user_id) references users(user_id)
	on delete cascade,
    constraint fk_friends_friend
	foreign key (friend_id)references users(user_id)
	on delete cascade
);

create index idx_posts_created_at
on posts(created_at);

insert into users (username, password, email)
values ('an', '123456', 'an@gmail.com'),
('binh', '123456', 'binh@gmail.com'),
('chi', '123456', 'chi@gmail.com');

insert into posts (user_id, content)
values (1, 'xin chao moi nguoi'),
(2, 'hom nay troi dep'),
(3, 'dang hoc sql');

insert into likes (user_id, post_id)
values (2, 1),
(3, 1),
(1, 2);

insert into comments (post_id, user_id, content)
values (1, 2, 'bai viet hay'),
(1, 3, 'dong y'),
(2, 1, 'chuan roi');

insert into friends (user_id, friend_id, status)
values (1, 2, 'accepted'),
(1, 3, 'accepted'),
(2, 3, 'pending');

create view view_user_info as
select user_id, username, email, created_at
from users;

create view view_post_statistics as
select p.post_id, p.content, u.username,
    count(distinct l.user_id) as total_likes,
    count(distinct c.comment_id) as total_comments
from posts p
join users u on p.user_id = u.user_id
left join likes l on p.post_id = l.post_id
left join comments c on p.post_id = c.post_id
where p.is_deleted = false
group by p.post_id, p.content, u.username;

delimiter //

create procedure sp_add_user(
    in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100)
)
begin
    if exists (
        select 1
        from users
        where email = p_email
    ) then
        signal sqlstate '45000'
        set message_text = 'email da duoc su dung';
    else
        insert into users(username, password, email)
        values (p_username, p_password, p_email);
    end if;
end //
delimiter ;

delimiter //

create procedure sp_create_post(
    in p_user_id int,
    in p_content text,
    out p_new_post_id int
)
begin
    insert into posts(user_id, content)
    values (p_user_id, p_content);

    set p_new_post_id = last_insert_id();
end //
delimiter ;

delimiter //

create procedure sp_get_friends(
    in p_user_id int,
    in p_limit int,
    in p_offset int
)
begin
    select u.user_id, u.username, u.email
    from friends f
    join users u on u.user_id = f.friend_id
    where f.user_id = p_user_id and f.status = 'accepted'
    limit p_limit offset p_offset;
end //
delimiter ;