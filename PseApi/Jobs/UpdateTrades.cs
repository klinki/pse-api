using Microsoft.Extensions.Logging;
using PseApi.Services;
using Quartz;
using System;
using System.Threading;
using System.Threading.Tasks;

namespace PseApi.Jobs
{
    public class UpdateTrades : IJob
    {
        /// <summary>
        /// The longest gap the job closes in one run. Older gaps are left to api/trades/day/{day}.
        /// </summary>
        internal const int MaxCatchUpDays = 366;

        private readonly ILogger<UpdateTrades> _logger;
        private readonly ITradeService _tradeService;
        private readonly TimeProvider _timeProvider;

        public UpdateTrades(ILogger<UpdateTrades> logger, ITradeService tradeService, TimeProvider timeProvider)
        {
            _logger = logger;
            _tradeService = tradeService;
            _timeProvider = timeProvider;
        }

        /// <summary>
        /// Downloads the trades of every weekday since the last stored day, up to today, so days missed while
        /// the service was down are caught up. Days without data (holidays) are skipped. A failed download
        /// stops the run, and the next run starts again after the last stored day.
        /// </summary>
        public async ValueTask Execute(IJobExecutionContext context, CancellationToken cancellationToken)
        {
            _logger.LogInformation("Started {Name} execution", nameof(UpdateTrades));

            DateTime today = _timeProvider.GetLocalNow().Date;
            DateTime? lastDownloaded = await _tradeService.GetLastDownloadedDay();
            DateTime firstDay = FirstDayToDownload(lastDownloaded, today);

            if (firstDay < today && lastDownloaded.HasValue && lastDownloaded.Value.AddDays(1) < firstDay)
            {
                _logger.LogWarning("Last stored day {LastDay:yyyy-MM-dd} is more than {MaxDays} days ago; catching up from {FirstDay:yyyy-MM-dd}",
                    lastDownloaded, MaxCatchUpDays, firstDay);
            }

            for (DateTime day = firstDay; day <= today; day = day.AddDays(1))
            {
                cancellationToken.ThrowIfCancellationRequested();

                if (day.DayOfWeek == DayOfWeek.Saturday || day.DayOfWeek == DayOfWeek.Sunday)
                {
                    continue;
                }

                try
                {
                    await _tradeService.GetTradesForDay(day);
                }
                catch (TradingDataNotFoundException)
                {
                    // Exchange holiday, or the day is not published yet
                    _logger.LogInformation("No trading data for {Date:yyyy-MM-dd}", day);
                }
            }

            _logger.LogInformation("Finished {Name} execution", nameof(UpdateTrades));
        }

        internal static DateTime FirstDayToDownload(DateTime? lastDownloaded, DateTime today)
        {
            if (!lastDownloaded.HasValue || lastDownloaded.Value.Date >= today)
            {
                return today;
            }

            DateTime next = lastDownloaded.Value.Date.AddDays(1);
            DateTime earliest = today.AddDays(-MaxCatchUpDays);

            return next < earliest ? earliest : next;
        }
    }
}
