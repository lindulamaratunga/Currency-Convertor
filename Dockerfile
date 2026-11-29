# Build the API
FROM mcr.microsoft.com/dotnet/sdk:11.0 AS build
WORKDIR /src

COPY ["Money/Money.Api.csproj", "Money/"]
COPY ["Money.Application/Money.Application.csproj", "Money.Application/"]
COPY ["Money.Infrastructure/Money.Infrastructure.csproj", "Money.Infrastructure/"]
COPY ["Money.Domain/Money.Domain.csproj", "Money.Domain/"]

RUN dotnet restore "Money/Money.Api.csproj"

COPY . .
WORKDIR /src/Money
RUN dotnet publish "Money.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Run the API
FROM mcr.microsoft.com/dotnet/aspnet:11.0 AS final
WORKDIR /app

# SQLite and Serilog write under the app directory. The image runs as the
# non-root app user, so those folders must exist and be writable.
RUN mkdir -p /app/data /app/logs \
    && chown -R $APP_UID:$APP_UID /app

COPY --from=build --chown=$APP_UID:$APP_UID /app/publish .

USER $APP_UID

ENV ASPNETCORE_URLS=http://+:8080 \
    ASPNETCORE_ENVIRONMENT=Production \
    ConnectionStrings__DefaultConnection="Data Source=/app/data/CurrencyConverter.db"

EXPOSE 8080

ENTRYPOINT ["dotnet", "Money.Api.dll"]
