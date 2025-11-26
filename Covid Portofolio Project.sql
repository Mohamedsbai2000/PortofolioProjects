Select * 
from Portoflioproject..CovidDeaths
where continent is not null
order by 3,4


--Select * 
--from Portoflioproject..CovidVaccinations
--order by 3,4

Select Location, date, total_cases,new_cases,total_deaths, population
from Portoflioproject..CovidDeaths
order by 1,2

--Looking at Total cases vs total Deaths
-- Show likelihood of dying if you contract covid in your country
Select Location, date, total_cases,total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from Portoflioproject..CovidDeaths
where location like '%states%'
order by 1,2

--lookin at total cases vs population
-- Shows what percentage of population got covid

Select Location, date, population, total_cases, (total_cases/population)*100 as DeathPercentage
from Portoflioproject..CovidDeaths
--where location like '%states%'
order by 1,2


--looking at countries whith highest infection rate compared to pop


Select Location, population, MAX(total_cases) as HighestInfectcount , MAX((total_cases/population))*100 as percentpopulationinfect
from Portoflioproject..CovidDeaths
--where location like '%states%'
group by location,population
order by percentpopulationinfect desc

--showing countries whith highest death count per population


Select Location, MAX(cast(total_deaths as int)) as TotalDeathCOunt
from Portoflioproject..CovidDeaths
--where location like '%states%'
where continent is not null
group by location
order by TotalDeathCOunt desc


--let's break things down by continent

--showing contintents with the highest death count per population

Select continent, MAX(cast(total_deaths as int)) as TotalDeathCOunt
from Portoflioproject..CovidDeaths
--where location like '%states%'
where continent is not null
group by continent
order by TotalDeathCOunt desc



--global number

Select  sum(new_cases) as total_cases,sum(cast(new_deaths as int)) as total_deaths ,sum(cast(new_deaths as int))/sum(new_cases)*100 as deathperc
from Portoflioproject..CovidDeaths
--where location like '%states%'
where continent is not null
--group by date
order by 1,2

-- Looking at total population vs vaccination


select dea.continent, dea.location, dea.date,
dea.population, vac.new_vaccinations
, sum(convert(int,vac.new_vaccinations)) over (Partition by dea.location order by dea.location,
dea.date) as RollingPeaopleVaccinated
--,(RollingPeaopleVaccinated/population)*100
from Portoflioproject..CovidDeaths dea
join Portoflioproject..CovidVaccinations vac
 on dea.location = vac.location
 and dea.date = vac.date
where dea.continent is not null
order by 2,3


--use cte

with PopvsVac (continet, location , date , population,new_vaccinations, RollingPeaopleVaccinated)
as
(
select dea.continent, dea.location, dea.date,
dea.population, vac.new_vaccinations
, sum(convert(int,vac.new_vaccinations)) over (Partition by dea.location order by dea.location,
dea.date) as RollingPeaopleVaccinated
--,(RollingPeaopleVaccinated/population)*100
from Portoflioproject..CovidDeaths dea
join Portoflioproject..CovidVaccinations vac
 on dea.location = vac.location
 and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
select *, (RollingPeaopleVaccinated/population)*100
from PopvsVac


--Temp table
drop table if exists #PercentPopulationVaccinated
create table #PercentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeaopleVaccinated numeric
)

insert into #PercentPopulationVaccinated
select dea.continent, dea.location, dea.date,
dea.population, vac.new_vaccinations
, sum(convert(int,vac.new_vaccinations)) over (Partition by dea.location order by dea.location,
dea.date) as RollingPeaopleVaccinated
--,(RollingPeaopleVaccinated/population)*100
from Portoflioproject..CovidDeaths dea
join Portoflioproject..CovidVaccinations vac
 on dea.location = vac.location
 and dea.date = vac.date
where dea.continent is not null
--order by 2,3

select *, (RollingPeaopleVaccinated/population)*100
from #PercentPopulationVaccinated

-- creating view to store data for later visualizations

USE Portoflioproject;
GO


create view Percentpopulationvaccinated as
select dea.continent, dea.location, dea.date,
dea.population, vac.new_vaccinations
, sum(convert(int,vac.new_vaccinations)) over (Partition by dea.location order by dea.location,
dea.date) as RollingPeaopleVaccinated
--,(RollingPeaopleVaccinated/population)*100
from Portoflioproject..CovidDeaths dea
join Portoflioproject..CovidVaccinations vac
 on dea.location = vac.location
 and dea.date = vac.date
where dea.continent is not null
--order by 2,3



select * from Percentpopulationvaccinated