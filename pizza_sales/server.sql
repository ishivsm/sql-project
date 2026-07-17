create database tablue;
use tablue;

create table student(
stdname varchar(50) not null,
stdage int not null,
stdph bigint unique,
stdadd varchar(50),
stdmail varchar(50) unique );


insert into student values
('rahul',19,9370750207,'pune','rahul.com'),
('ajay',29,9374450207,'mumbai','ajay.com'),
('vijay',17,9341750207,'nanded','vijay.com'),
('krishna',19,9370774207,'pune','krishna.com'),
('nitin',21,9374650207,'pune','nitin.com'),
('lokesh',19,9370757807,'hyd','lokesh.com');

select * from student;