using FFMpegCore;
using FFMpegCore.Enums;
using FFMpegCore.Pipes;

namespace StreamShorts.Library.Media;

/// <summary>
/// Represents a service for processing video files using FFMpeg.
/// </summary>
/// <inheritdoc/>
internal sealed class FFMpegService : IVideoService
{
  public async Task<bool> ExtractAudioFromVideoAsync(Stream video, Stream audio)
  {
    var inputArguments = video is FileStream videoFileStream
      ? FFMpegArguments.FromFileInput(videoFileStream.Name)
      : FFMpegArguments.FromPipeInput(new StreamPipeSource(video));

    Action<FFMpegOutputOptions> arguments = static o => o.DisableVideo().ForceFormat("mp3");

    var processor = audio is FileStream audioFileStream
      ? inputArguments.OutputToFile(audioFileStream.Name, addArguments: arguments)
      : inputArguments.OutputToPipe(new StreamPipeSink(audio), addArguments: arguments);

    var result = await processor.ProcessAsynchronously().ConfigureAwait(false);
    return result.Success;
  }

  public async Task CreateClipFromVideoAsync(
    string sourcePath,
    string destinationPath,
    TimeSpan startTime,
    TimeSpan endTime,
    TimeSpan? buffer = null
  )
  {
    var start = startTime - (buffer ?? TimeSpan.Zero);
    if (start < TimeSpan.Zero)
    {
      start = TimeSpan.Zero;
    }

    var end = endTime + (buffer ?? TimeSpan.Zero);
    var duration = end - start;

    var arguments = FFMpegArguments
      .FromFileInput(sourcePath, verifyExists: false, options => options.WithStartTime(start))
      .OutputToFile(destinationPath, overwrite: true, options => options.WithDuration(duration));

    await arguments.ProcessAsynchronously().ConfigureAwait(false);
  }
}
