using System;
using System.Net.Http;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using PseApi.Services;

namespace PseApi.Configuration
{
    /// <summary>
    /// DI Container configuration class.
    /// </summary>
    public static class DIConfiguration
    {
        private const string PseHttpClient = "ftp.pse.cz";

        /// <summary>
        /// Extension method registering services to DI container
        /// </summary>
        /// <param name="services"></param>
        /// <param name="configuration"></param>
        /// <returns></returns>
        public static IServiceCollection ConfigureDI(this IServiceCollection services, IConfiguration configuration)
        {
            services.AddScoped<ITradeService, TradeService>();
            services.AddScoped<StockService>();
            services.AddHttpClient(PseHttpClient, client => client.Timeout = TimeSpan.FromMinutes(1));
            services.AddTransient(serviceProvider => new FinSharp.PragueStockExchange.PragueStockExchangeApiClient(
                serviceProvider.GetRequiredService<IHttpClientFactory>().CreateClient(PseHttpClient)));
            services.TryAddSingleton(TimeProvider.System);
            services.AddTransient<AppInfoService>();

            return services;
        }
    }
}
