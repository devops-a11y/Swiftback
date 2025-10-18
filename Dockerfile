#See https://aka.ms/customizecontainer to learn how to customize your debug container and how Visual Studio uses this Dockerfile to build your images for faster debugging.

#Depending on the operating system of the host machines(s) that will build or run the containers, the image specified in the FROM statement may need to be changed.
#For more information, please see https://aka.ms/containercompat

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 80

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["Registration_Verto/Registration_Verto.csproj", "Registration_Verto/"]
RUN dotnet restore "Registration_Verto/Registration_Verto.csproj"
COPY . .
WORKDIR "/src/Registration_Verto"
RUN dotnet build "Registration_Verto.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "Registration_Verto.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "Registration_Verto.dll"]