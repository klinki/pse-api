using System;

namespace PseApi.Controllers.Dto
{
    public class VersionDto
    {
        public string Version { get; set; } = string.Empty;
        public DateTime BuildDate { get; set; }
    }
}
