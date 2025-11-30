--Cleaning Data in sql queries

select * from Portoflioproject.dbo.NashvilleHousing

--standardize data format

select SaleDateConverted, convert(Date,SaleDate)
from Portoflioproject.dbo.NashvilleHousing

update NashvilleHousing set SaleDate = convert(date,saledate)

Alter table NashvilleHousing add SaleDateConverted Date;

update NashvilleHousing set SaleDateConverted = convert(date,saledate)

--Populate Property Adress Data

Select *
from Portoflioproject.dbo.NashvilleHousing


--where PropertyAddress is null
order by Parcelid


select a.parcelid, a.propertyaddress, b.parcelid, b.propertyaddress,
isnull(a.propertyaddress,b.propertyaddress)
from portoflioproject.dbo.nashvillehousing a
join portoflioproject.dbo.nashvillehousing b
 on a.parcelid = b.parcelid
 and a.uniqueid <> b.uniqueid
 where a.propertyaddress is null


 update a
 set propertyaddress = isnull(a.propertyaddress,b.propertyaddress)
 from portoflioproject.dbo.nashvillehousing a
join portoflioproject.dbo.nashvillehousing b
 on a.parcelid = b.parcelid
 and a.uniqueid <> b.uniqueid
  where a.propertyaddress is null

  --breaking out address into individual columns (address, city, state)

  select propertyaddress 
  from Portoflioproject.dbo.nashvillehousing

  select
  SUBSTRING(propertyaddress, 1, charindex(',',propertyaddress)-1) as address,
  SUBSTRING(propertyaddress, charindex(',',propertyaddress)+1, len(propertyaddress)) as address  
  from Portoflioproject.dbo.nashvillehousing

 

Alter table Portoflioproject.dbo.nashvillehousing add PropertySplitAdress nvarchar(255);

update Portoflioproject.dbo.nashvillehousing set PropertySplitAdress = SUBSTRING(propertyaddress, 1, charindex(',',propertyaddress)-1)




Alter table Portoflioproject.dbo.nashvillehousing add PropertySplitCity nvarchar(255);

update Portoflioproject.dbo.nashvillehousing set PropertySplitCity = SUBSTRING(propertyaddress, charindex(',',propertyaddress)+1,len(propertyaddress ))

select *
from Portoflioproject.dbo.nashvillehousing

select owneraddress from Portoflioproject.dbo.nashvillehousing

select 
parsename(replace(owneraddress,',','.'),3),
parsename(replace(owneraddress,',','.'),2),
parsename(replace(owneraddress,',','.'),1)
from Portoflioproject.dbo.nashvillehousing
where owneraddress is not null

Alter table Portoflioproject.dbo.nashvillehousing add OwnerSplitAdress nvarchar(255);

update Portoflioproject.dbo.nashvillehousing set OwnerSplitAdress = parsename(replace(owneraddress,',','.'),3)




Alter table Portoflioproject.dbo.nashvillehousing add OwnerSplitCity nvarchar(255);

update Portoflioproject.dbo.nashvillehousing set OwnerSplitCity = parsename(replace(owneraddress,',','.'),2)



Alter table Portoflioproject.dbo.nashvillehousing add OwnerSplitState nvarchar(255);

update Portoflioproject.dbo.nashvillehousing set OwnerSplitState = parsename(replace(owneraddress,',','.'),1)


select *
from Portoflioproject.dbo.nashvillehousing

--change y an n to yes and no in "sold as vacant" field

select distinct(soldasvacant) , count(soldasvacant)
from Portoflioproject.dbo.nashvillehousing
group by soldasvacant
order by 2

select soldasvacant,
CASE when soldasvacant = 'y' then 'yes'
	 when soldasvacant = 'n' then 'no'
	else soldasvacant
	end
	from Portoflioproject.dbo.nashvillehousing

update Portoflioproject.dbo.nashvillehousing set soldasvacant =
CASE when soldasvacant = 'y' then 'yes'
	 when soldasvacant = 'n' then 'no'
	else soldasvacant
	end


--remove duplicates


with rownumcte as (
select *,
ROW_NUMBER() over (
partition by parcelid,propertyaddress,saleprice,saledate,legalreference
order by uniqueid) row_num
from Portoflioproject.dbo.nashvillehousing
--order by parcelid
)
delete from rownumcte 
where row_num > 1
--order by propertyaddress


select *
from Portoflioproject.dbo.nashvillehousing


--delete unused columns

alter table Portoflioproject.dbo.nashvillehousing
drop column owneraddress, taxdistrict, propertyaddress

select *
from Portoflioproject.dbo.nashvillehousing

alter table Portoflioproject.dbo.nashvillehousing
drop column saledate