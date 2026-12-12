//
//  SPEGameOverViewController.m
//  Spedition
//
//  Created by Hanzzo on 18.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//
#import <AVFoundation/AVFoundation.h>
#import "SPEGameOverViewController.h"
#import "SPEPlayerView.h"


@interface SPEGameOverViewController ()
@property (weak, nonatomic) IBOutlet UILabel *Player1Label;
@property (weak, nonatomic) IBOutlet UILabel *Player2Label;
@property (weak, nonatomic) IBOutlet UILabel *Player3Label;
@property (weak, nonatomic) IBOutlet UILabel *Player4Label;
@property (weak, nonatomic) IBOutlet UILabel *Player1MoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *Player2MoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *Player3MoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *Player4MoneyLabel;
@property (weak, nonatomic) IBOutlet UIView *player1View;
@property (weak, nonatomic) IBOutlet UIView *player2View;
@property (weak, nonatomic) IBOutlet UIView *player3View;
@property (weak, nonatomic) IBOutlet UIView *player4View;
@property (weak, nonatomic) IBOutlet UIView *scoreView;
@property (weak, nonatomic) IBOutlet UIButton *pointsButton;
@property (weak, nonatomic) IBOutlet UIButton *bestScoreButton;
@property (weak, nonatomic) IBOutlet UILabel *finalScoreLabel;

@property (nonatomic, strong) AVPlayerLayer *layer;

@end

@implementation SPEGameOverViewController
@synthesize delegate;

BOOL _showingPoints = NO;
BOOL _showingBestScore = NO;
NSArray* _sortedPlayers;
NSUInteger _lastBestScore;

- (IBAction)bestScoreTap:(id)sender
{
    AudioServicesPlaySystemSound(clickSoundGO);

    [UIView transitionWithView:self.scoreView
                      duration:1.0
                       options:UIViewAnimationOptionTransitionFlipFromLeft
                    animations:^{} completion:^(BOOL finished) {}];

    if(_showingBestScore)
    {
        _showingBestScore = NO;
        [self.finalScoreLabel setText:R_FINAL_SCORE];
        [self.bestScoreButton setTitle:R_BEST_SCORE forState:UIControlStateNormal];

        _showingPoints = NO;
        [self.pointsButton setTitle:R_SHOW_POINTS forState:UIControlStateNormal];
        [self.pointsButton setHidden:NO];
        [self showPlayerDataUsingPoints:NO];
    }
    else
    {
        _showingBestScore = YES;

        [self.finalScoreLabel setText:R_BEST_SCORE];
        [self.bestScoreButton setTitle:R_FINAL_SCORE forState:UIControlStateNormal];
        [self.pointsButton setHidden:YES];

        NSArray* bestScore = [SPETools loadBestScoreTable];
        if([bestScore count] > 0)
        {
            self.player1View.hidden = NO;
            self.player1View.backgroundColor = [UIColor whiteColor];
            self.player1View.layer.cornerRadius = 8.0;
            self.Player1Label.text = [NSString stringWithFormat:@"1. %@", ((SPEPlayer*)[bestScore objectAtIndex:0]).name];
            self.Player1MoneyLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)((SPEPlayer*)[bestScore objectAtIndex:0]).score];
        } else self.player1View.hidden = YES;
        if([bestScore count] > 1)
        {
            self.player2View.hidden = NO;
            self.player2View.backgroundColor = [UIColor whiteColor];
            self.player2View.layer.cornerRadius = 8.0;
            self.Player2Label.text = [NSString stringWithFormat:@"2. %@", ((SPEPlayer*)[bestScore objectAtIndex:1]).name];
            self.Player2MoneyLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)((SPEPlayer*)[bestScore objectAtIndex:1]).score];
        } else self.player2View.hidden = YES;
        if([bestScore count] > 2)
        {
            self.player3View.hidden = NO;
            self.player3View.backgroundColor = [UIColor whiteColor];
            self.player3View.layer.cornerRadius = 8.0;
            self.Player3Label.text = [NSString stringWithFormat:@"3. %@", ((SPEPlayer*)[bestScore objectAtIndex:2]).name];
            self.Player3MoneyLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)((SPEPlayer*)[bestScore objectAtIndex:2]).score];
        } else self.player3View.hidden = YES;
        if([bestScore count] > 3)
        {
            self.player4View.hidden = NO;
            self.player4View.backgroundColor = [UIColor whiteColor];
            self.player4View.layer.cornerRadius = 8.0;
            self.Player4Label.text = [NSString stringWithFormat:@"4. %@", ((SPEPlayer*)[bestScore objectAtIndex:3]).name];
            self.Player4MoneyLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)((SPEPlayer*)[bestScore objectAtIndex:3]).score];
        } else self.player4View.hidden = YES;
    }
}

- (IBAction)playAgainTap:(UIButton *)sender
{
    AudioServicesPlaySystemSound(clickSoundGO);

    id<SPEGameEndDelegate> strongDelegate = self.delegate;
    [strongDelegate endGame];

    [self dismissViewControllerAnimated:YES completion:nil];
    
}

- (IBAction)showPointsTap:(UIButton *)sender
{
    AudioServicesPlaySystemSound(clickSoundGO);
    
    if(_showingPoints)
    {
        _showingPoints = NO;
        [self.pointsButton setTitle:R_SHOW_POINTS forState:UIControlStateNormal];
        [self showPlayerDataUsingPoints:NO];
    }
    else
    {
        _showingPoints = YES;
        [self.pointsButton setTitle:R_SHOW_MONEY forState:UIControlStateNormal];
        [self showPlayerDataUsingPoints:YES];
    }
}

CGFloat _screenWidth;
CGFloat _screenHeight;

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(playVideoBackground)
                                                 name:@"appDidBecomeActive"
                                               object:nil];

    _screenWidth = self.view.bounds.size.width;
    _screenHeight = self.view.bounds.size.height;
    CGFloat swp;
    if(_screenHeight > _screenWidth)
    {
        swp = _screenWidth;
        _screenWidth = _screenHeight;
        _screenHeight = swp;
    }

    //------- sound init -------
    NSString *path;
    NSURL *pathURL;

    path  = [[NSBundle mainBundle] pathForResource:@"click3" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &clickSoundGO);

    path  = [[NSBundle mainBundle] pathForResource:@"winner2" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &winnerSound);

    //--------------

    NSSortDescriptor* sortByMoney = [NSSortDescriptor sortDescriptorWithKey:@"money" ascending:NO];
    NSSortDescriptor* sortByScore = [NSSortDescriptor sortDescriptorWithKey:@"score" ascending:NO];
    NSPredicate *aiPred = [NSPredicate predicateWithFormat:@"isAI == NO"];

    NSArray* best = [SPETools loadBestScoreTable];
    _lastBestScore = [best count]==4? ((SPEPlayer*)[best lastObject]).score : 0; //save for future use

    _sortedPlayers = [self.game.players sortedArrayUsingDescriptors:@[sortByMoney]];
    [self showPlayerDataUsingPoints:NO];

    NSArray *humanPlayers = [self.game.players filteredArrayUsingPredicate:aiPred];
    NSArray* combinedTable = best? [best arrayByAddingObjectsFromArray:humanPlayers] : [NSArray arrayWithArray:humanPlayers];
    combinedTable = [combinedTable sortedArrayUsingDescriptors:@[sortByScore]];
    NSArray* top = [combinedTable count]>4? [combinedTable subarrayWithRange:NSMakeRange(0, 4)] : combinedTable;
    if([self.game.players count]>1)
        [SPETools saveBestScoreTable:top];

    self.scoreView.layer.borderWidth = 3.0;
    self.scoreView.layer.borderColor = [UIColor blackColor].CGColor;

    [self playVideoBackground];

    _showingBestScore = NO;
    [self.finalScoreLabel setText:R_FINAL_SCORE];
    [self.bestScoreButton setTitle:R_BEST_SCORE forState:UIControlStateNormal];

    _showingPoints = NO;
    [self.pointsButton setTitle:R_SHOW_POINTS forState:UIControlStateNormal];

    //bug fix:game over screen: amount too long JP
    [self.Player1MoneyLabel setAdjustsFontSizeToFitWidth:YES];
    [self.Player2MoneyLabel setAdjustsFontSizeToFitWidth:YES];
    [self.Player3MoneyLabel setAdjustsFontSizeToFitWidth:YES];
    [self.Player4MoneyLabel setAdjustsFontSizeToFitWidth:YES];

    [SPETools saveGame:nil];

    //play winner sound if best score achieved
    for (SPEPlayer* winner in humanPlayers)
    {
        if(winner.score > _lastBestScore && [self.game.players count]>1)
        {
            AudioServicesPlaySystemSound(winnerSound);
            break;
        }
    }
}

-(void)showPlayerDataUsingPoints:(BOOL)usePoints //ForPlayers:(NSArray*)sortedPlayers
{
    SPEPlayer *p1 =  ((SPEPlayer*)[_sortedPlayers objectAtIndex:0]);
    p1.score = p1.money / self.game.cardLimit;
    self.Player1Label.text = p1.name;
    NSString* cupSign = (_lastBestScore < p1.score && !p1.isAI && [self.game.players count]>1)? @"🏆":@"";
    self.Player1MoneyLabel.text = usePoints? [NSString stringWithFormat:@"%@ %lu", cupSign, (unsigned long)p1.score] : [NSString stringWithFormat:@"%@ %@", cupSign, [SPETools getMoneyStringFromInt:p1.money withCurrency:[self.game getCurrencyCode]]];
    self.player1View.backgroundColor = p1.color;
    self.player1View.layer.cornerRadius = 8.0;


    if([self.game.players count]>1)
    {
        SPEPlayer *p2 =  ((SPEPlayer*)[_sortedPlayers objectAtIndex:1]);
        p2.score = p2.money / self.game.cardLimit;
        self.Player2Label.text = p2.name;
        NSString* cupSign = (_lastBestScore < p2.score && !p2.isAI && [self.game.players count]>1)? @"🏆":@"";
        self.Player2MoneyLabel.text = usePoints? [NSString stringWithFormat:@"%@ %lu", cupSign, (unsigned long)p2.score] : [NSString stringWithFormat:@"%@ %@", cupSign, [SPETools getMoneyStringFromInt:p2.money withCurrency:[self.game getCurrencyCode]]];
        self.player2View.backgroundColor = p2.color;
        self.player2View.layer.cornerRadius = 8.0;
        self.player2View.hidden = NO;
    }
    else self.player2View.hidden = YES;

    if([self.game.players count]>2)
    {
        SPEPlayer *p3 =  ((SPEPlayer*)[_sortedPlayers objectAtIndex:2]);
        p3.score = p3.money / self.game.cardLimit;
        self.Player3Label.text = p3.name;
        NSString* cupSign = (_lastBestScore < p3.score && !p3.isAI && [self.game.players count]>1)? @"🏆":@"";
        self.Player3MoneyLabel.text = usePoints? [NSString stringWithFormat:@"%@ %lu", cupSign, (unsigned long)p3.score] : [NSString stringWithFormat:@"%@ %@", cupSign, [SPETools getMoneyStringFromInt:p3.money withCurrency:[self.game getCurrencyCode]]];
        self.player3View.backgroundColor = p3.color;
        self.player3View.layer.cornerRadius = 8.0;
        self.player3View.hidden = NO;

    }
    else self.player3View.hidden = YES;

    if([self.game.players count]>3)
    {
        SPEPlayer *p4 =  ((SPEPlayer*)[_sortedPlayers objectAtIndex:3]);
        p4.score = p4.money / self.game.cardLimit;
        self.Player4Label.text = p4.name;
        NSString* cupSign = (_lastBestScore < p4.score && !p4.isAI && [self.game.players count]>1)? @"🏆":@"";
        self.Player4MoneyLabel.text = usePoints? [NSString stringWithFormat:@"%@ %lu", cupSign, (unsigned long)p4.score] : [NSString stringWithFormat:@"%@ %@", cupSign, [SPETools getMoneyStringFromInt:p4.money withCurrency:[self.game getCurrencyCode]]];
        self.player4View.backgroundColor = p4.color;
        self.player4View.layer.cornerRadius = 8.0;
        self.player4View.hidden = NO;
    }
    else self.player4View.hidden = YES;
}

- (void)playVideoBackground
{
    [self.layer removeFromSuperlayer];

    NSString *path = [[NSBundle mainBundle] pathForResource:UI_VIDEO_NAME ofType:@"mp4"];
    NSURL *myURL = [NSURL fileURLWithPath:path];
    AVPlayer *player = [AVPlayer playerWithURL:myURL];
    self.layer = [AVPlayerLayer layer];
    player.actionAtItemEnd = AVPlayerActionAtItemEndNone;
    [self.layer setPlayer: player];

    [self.layer setFrame:CGRectMake(0, 0, _screenWidth, _screenHeight)];
    [self.layer setBackgroundColor:[UIColor blackColor].CGColor];
    [self.layer setVideoGravity:AVLayerVideoGravityResizeAspectFill];

    [self.view.layer insertSublayer:self.layer atIndex:0];

    [player play];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(playerItemDidReachEnd:)
                                                 name:AVPlayerItemDidPlayToEndTimeNotification
                                               object:[player currentItem]];

}

- (void)playerItemDidReachEnd:(NSNotification *)notification
{
    AVPlayerItem *p = [notification object];
    [p seekToTime:kCMTimeZero];
}

SystemSoundID  clickSoundGO;
SystemSoundID  winnerSound;


-(void)viewDidDisappear:(BOOL)animated
{
    AudioServicesDisposeSystemSoundID(clickSoundGO);
    AudioServicesDisposeSystemSoundID(winnerSound);

}




@end
