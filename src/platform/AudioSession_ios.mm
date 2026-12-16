// iOS: sesión de audio en modo "Playback".
// Sin esto la música se silencia con el interruptor de silencio y se corta al bloquear la pantalla.
#import <AVFoundation/AVFoundation.h>

void nd_configureAudioSession()
{
    NSError *error = nil;
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayback error:&error];
    if (error) NSLog(@"AudioSession category error: %@", error);
    [session setActive:YES error:&error];
    if (error) NSLog(@"AudioSession activate error: %@", error);
}
