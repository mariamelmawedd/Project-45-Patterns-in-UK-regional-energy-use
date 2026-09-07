#Project 45: Patterns in UK energy region use


library(tidyverse)
library(ggplot2)

elec_data<- read.csv("elec_region_stacked_2005-22.csv")
gas_data<- read.csv("gas_region_stacked_2005-22.csv")

elec_data<- elec_data %>% filter(!(elec_data$Region %in% c("North East", "North West", "Yorkshire and The Humber", 
                                                          "East Midlands", "West Midlands", "East", "London", "South East",
                                                          "South West", "Inner London", "Outer London")))

elec_data<- elec_data %>% mutate(Region= case_when(
                                 Region=="Scotland (inc unallocated)" ~ "Scotland", 
                                 Region=="Great Britain (inc unallocated)" ~ "Great Britain", 
                                 TRUE ~ Region))
                                 
                                 
elec_data<- elec_data %>% filter(!(elec_data$Region %in% c("England and Wales (inc unallocated)", "England and Wales (unallocated)",
                                               "Great Britain (unallocated)", "Scotland (unallocated)", "Unallocated")))

elec_data<- elec_data %>% na.omit(elec_data)

gas_data<- gas_data %>% filter(!(gas_data$Region %in% c("North East", "North West", "Yorkshire and the Humber", 
                                                           "East Midlands", "West Midlands", "East", "London", "South East",
                                                           "South West", "Inner London", "Outer London")))

gas_data<- gas_data %>% mutate(Region= case_when(
  Region=="Scotland (inc unallocated)" ~ "Scotland", 
  Region=="Great Britain (inc unallocated)" ~ "Great Britain", 
  TRUE ~ Region))


gas_data<- gas_data %>% filter(!(gas_data$Region %in% c("England and Wales (inc unallocated)", "Unallocated England and Wales",
                                                           "Unallocated Great Britain", "Unallocated Scotland", "Unallocated")))


gas_data<- gas_data %>% na.omit(gas_data)


elec_data<- elec_data %>%
  rename_with( ~ paste0("Elec_", .), -c("Year", "Code", "Region"))

gas_data<- gas_data %>% rename_with( ~ paste0("Gas_", .), -c("Year", "Code", "Region"))

energy_data<- elec_data %>% full_join(gas_data, by=c("Year", "Code", "Region"))

energy_data<- energy_data %>% select(-c(Elec_E7_domestic_meters_thousands, Elec_E7_domestic_consumption_GWh,
                                     Elec_E7_domestic_mean_consumption_KWh_per_meter, Elec_E7_domestic_median_consumption_kWh_per_meter,
                                     Elec_Standard_domestic_meters_thousands, 
                                     Elec_Standard_domestic_consumption_GWh, Elec_Standard_domestic_mean_consumption_KWh, Elec_Standard_domestic_median_consumption_kWh_per_meter))


#compare consumption of elec by region, of gas by region
#compare by region consumption of elec and gas 

#electricity consumption with time by region
ggplot(elec_data, aes(y=Elec_All_consumption_GWh, x=Year, colour = factor(elec_data$Region)))+
  geom_line()

#gas consumption with time by region
ggplot(gas_data, aes(y=Gas_All_consumption_GWh, x=Year, colour = factor(gas_data$Region)))+
  geom_line()



########################################################3

## Compare of consumption with time IN ALL UK, great britain

# electricty consumption in all UK
elec_data %>%
  filter(Region == "Great Britain") %>%
  ggplot(aes(x = Year, y = Elec_All_consumption_GWh)) +
  geom_line(linewidth = 1) +
  labs(title = "UK Electricity Consumption Over Time", x = "Year", y = "Consumption (GWh)") +
  theme_minimal()


#Gas consumption in all UK

gas_data %>%
  filter(Region == "Great Britain") %>%
  ggplot(aes(x = Year, y = Gas_All_consumption_GWh)) +
  geom_line(linewidth = 1) +
  labs(title = "UK GAS Consumption Over Time", x = "Year", y = "Consumption (GWh)") +
  theme_minimal()


#comparison of gas and electricity consumption in the uk
gas_elec_UK<- energy_data %>% 
select(Year, Region, Elec_All_consumption_GWh, Gas_All_consumption_GWh) %>%
  pivot_longer(
    cols = c(Elec_All_consumption_GWh, Gas_All_consumption_GWh),
    names_to = "Fuel_Type",
    values_to = "Consumption_GWh"
  ) %>%
  mutate(Fuel_Type = recode(Fuel_Type,
                            "Elec_All_consumption_GWh" = "Electricity",
                            "Gas_All_consumption_GWh" = "Gas"
  )) 



# Comparison of gas and electricity consumption in the UK
a<- gas_elec_UK %>% filter(gas_elec_UK$Region=="Great Britain") %>% ggplot(aes(x=Year, y=Consumption_GWh, , colour = factor(Fuel_Type)))+
  geom_line()

#compare gas consumptin in uk by domestic and non domestic
b<-  energy_data %>%
  filter(Region == "Great Britain") %>%
  select(Year, Gas_Domestic_consumption_GWh, Gas_Non_domestic_consumption_GWh,
         Elec_Domestic_consumption_GWh, Elec_Non_domestic_consumption_GWh) %>%
  pivot_longer(
    cols = -Year,
    names_to = c("Fuel_Type", "Household_Type"),
    names_pattern = "(Gas|Elec)_(Domestic|Non_domestic)_consumption_GWh",
    values_to = "Consumption_GWh"
  ) %>%
  mutate(
    Fuel_Type = recode(Fuel_Type, "Gas" = "Gas", "Elec" = "Electricity"),
    Household_Type = recode(Household_Type, "Domestic" = "Domestic", "Non_domestic" = "Non-Domestic")
  ) %>% ggplot(aes(x=Year, y=Consumption_GWh, colour = factor(Household_Type)))+ geom_line() +facet_wrap(~ Fuel_Type)


c<-  energy_data %>%
  filter(Region == "Great Britain") %>%
  select(Year, Gas_All_consumption_GWh, Gas_All_mean_consumption_kWh_per_meter) %>%
  pivot_longer(
    cols = -Year,
    names_to = c("Fuel_Type", "Household_Type"),
    names_pattern = "(Gas|Elec)_(Domestic|Non_domestic)_consumption_GWh",
    values_to = "Consumption_GWh"
  ) %>%
  mutate(
    Fuel_Type = recode(Fuel_Type, "Gas" = "Gas", "Elec" = "Electricity"),
    Household_Type = recode(Household_Type, "Domestic" = "Domestic", "Non_domestic" = "Non-Domestic")
  )

#domestic people uses gas more, whereas non domestic uses electricity more. 
#gas is used more than electricity in both domains
#in general the usage of gas is higher in the UK


###################################################################################3