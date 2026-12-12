//
//  SPEViewController.m
//  Spedition
//
//  Created by Hanzzo on 15.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//
#import <AVFoundation/AVFoundation.h>
#import "SPEViewController.h"
#import "SPEBoardViewController.h"
#import "SPEBoardDesignViewController.h"
#import "SPEGameEngine.h"
#import "SPEStartupSettingsViewController.h"

#define AI_TAG_RANGE        20
#define HUMAN_TAG_RANGE     10
#define PLAYER_SWITCH_TAG   99

@interface SPEViewController () <StarupSettingsDelegate>
@property (weak, nonatomic) IBOutlet UILabel *contractsLabel;
@property (weak, nonatomic) IBOutlet UIStepper *contractsStepper;
@property (weak, nonatomic) IBOutlet UISwitch *auctionSwitch;
@property (weak, nonatomic) IBOutlet UILabel *contractExpiringLabel;
@property (weak, nonatomic) IBOutlet UIStepper *contractExpiringStepper;
@property (weak, nonatomic) IBOutlet UIView *playersContainerView;

@property (weak, nonatomic) IBOutlet UITextField *playerNameText;
@property (weak, nonatomic) IBOutlet UITextField *playerTwoNameText;
@property (weak, nonatomic) IBOutlet UITextField *playerThreeNameText;
@property (weak, nonatomic) IBOutlet UITextField *playerFourNameText;
@property (weak, nonatomic) IBOutlet UITextField *aiPlayerName;
@property (weak, nonatomic) IBOutlet UITextField *aiPlayerTwoNameText;
@property (weak, nonatomic) IBOutlet UITextField *aiPlayerThreeNameText;
@property (weak, nonatomic) IBOutlet UITextField *aiPlayerFourNameText;
@property (weak, nonatomic) IBOutlet UIButton *mapButton;
@property (weak, nonatomic) IBOutlet UIButton *playButton;

@property (weak, nonatomic) IBOutlet UISwitch *hum1Switch;
@property (weak, nonatomic) IBOutlet UISwitch *hum2Switch;
@property (weak, nonatomic) IBOutlet UISwitch *hum3Switch;
@property (weak, nonatomic) IBOutlet UISwitch *hum4Switch;
@property (weak, nonatomic) IBOutlet UISwitch *ai1Switch;
@property (weak, nonatomic) IBOutlet UISwitch *ai2Switch;
@property (weak, nonatomic) IBOutlet UISwitch *ai3Switch;
@property (weak, nonatomic) IBOutlet UISwitch *ai4Switch;

@property (weak, nonatomic) IBOutlet UIButton *continueButton;
@property (nonatomic) SPEGameEngine *savedGame;

@property (nonatomic) SPEConfirmDialog *confirmDialogPlay;
@property (nonatomic) UIView* dim;

@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, strong) AVPlayerLayer *layer;

@property (nonatomic) SPEGameSettings* settings;
@end

@implementation SPEViewController


NSUInteger _currectActivePlayers;
BOOL confirmed;
MapType _selectedMapType = europe;
CGFloat _screenWidth;
CGFloat _screenHeight;

- (IBAction)tapUseAuction:(id)sender
{
    self.settings.useAuction = self.auctionSwitch.isOn;
}
- (IBAction)expiringTap:(UIStepper *)sender
{
    self.settings.expireContracts = (NSUInteger)sender.value;

    if(self.settings.expireContracts == 0)
    {
        self.contractExpiringLabel.text = R_OFF;
    }
    else
    {
        self.contractExpiringLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)self.settings.expireContracts];
    }

}

- (IBAction)mapTap:(id)sender
{
    AudioServicesPlaySystemSound(clickSound);

    if(_selectedMapType == europe)
    {
        self.settings.mapType = unitedstates;
        _selectedMapType = unitedstates;
        [self.mapButton setTitle:R_EAST_US forState:UIControlStateNormal];
    }
    else if(_selectedMapType == unitedstates)
    {
        self.settings.mapType = japan;
        _selectedMapType = japan;
        [self.mapButton setTitle:R_JAPAN forState:UIControlStateNormal];
    }
    else if(_selectedMapType == japan)
    {
        self.settings.mapType = europe;
        _selectedMapType = europe;
        [self.mapButton setTitle:R_EUROPE forState:UIControlStateNormal];
    }
}

-(IBAction)dismissKeyboard:(id)sender
{
    [sender resignFirstResponder];
}

-(SPEConfirmDialog *)confirmDialogPlay
{
    if(!_confirmDialogPlay) _confirmDialogPlay = [[SPEConfirmDialog alloc] initWithFrame:CGRectMake(0, 0, 500.0, 80.0)];
    [_confirmDialogPlay setCenter:self.view.center];
    [_confirmDialogPlay.message setAdjustsFontSizeToFitWidth:YES];
    return _confirmDialogPlay;
}

-(UIView *)dim
{
    if(!_dim)
    {
        _dim = [[UIView alloc] initWithFrame:self.view.frame];
        _dim.backgroundColor = [UIColor blackColor];
        _dim.alpha = UI_DIM_ALPHA;
    }
    return _dim;
}

- (void)playVideoBackground
{
    [self.layer removeFromSuperlayer];

    NSString *path = [[NSBundle mainBundle] pathForResource:UI_VIDEO_NAME ofType:@"mp4"];
    NSURL *myURL = [NSURL fileURLWithPath:path];
    self.player = [AVPlayer playerWithURL:myURL];
    self.layer = [AVPlayerLayer layer];
    self.player.actionAtItemEnd = AVPlayerActionAtItemEndNone;
    [self.layer setPlayer: self.player];

    [self.layer setFrame:CGRectMake(0, 0, _screenWidth, _screenHeight)];


    [self.layer setBackgroundColor:[UIColor blackColor].CGColor];
    [self.layer setVideoGravity:AVLayerVideoGravityResizeAspectFill];

    [self.view.layer insertSublayer:self.layer atIndex:0];
    
    [self.player play];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(playerItemDidReachEnd:)
                                                 name:AVPlayerItemDidPlayToEndTimeNotification
                                               object:[self.player currentItem]];

}

- (void)playerItemDidReachEnd:(NSNotification *)notification
{
    AVPlayerItem *p = [notification object];
    [p seekToTime:kCMTimeZero];
}

- (IBAction)contractsStepperTap:(UIStepper*)sender
{
    self.settings.cardLimit = (NSUInteger)sender.value;
    self.contractsLabel.text = [NSString stringWithFormat:@"%d", (int)sender.value];
}



- (IBAction)playerSwitched:(UISwitch *)sender
{
    if(sender == self.hum1Switch)
    {
        [self.playerNameText setEnabled:sender.isOn];
        [self.playerNameText setBackgroundColor:sender.isOn? [UIColor whiteColor]:[UIColor lightGrayColor]];
    }
    if(sender == self.hum2Switch)
    {
        [self.playerTwoNameText setEnabled:sender.isOn];
        [self.playerTwoNameText setBackgroundColor:sender.isOn? [UIColor whiteColor]:[UIColor lightGrayColor]];
    }
    if(sender == self.hum3Switch)
    {
        [self.playerThreeNameText setEnabled:sender.isOn];
        [self.playerThreeNameText setBackgroundColor:sender.isOn? [UIColor whiteColor]:[UIColor lightGrayColor]];
    }
    if(sender == self.hum4Switch)
    {
        [self.playerFourNameText setEnabled:sender.isOn];
        [self.playerFourNameText setBackgroundColor:sender.isOn? [UIColor whiteColor]:[UIColor lightGrayColor]];
    }
    if(sender == self.ai1Switch)
    {
        [self.aiPlayerName setEnabled:sender.isOn];
        [self.aiPlayerName setBackgroundColor:sender.isOn? [UIColor whiteColor]:[UIColor lightGrayColor]];
    }
    if(sender == self.ai2Switch)
    {
        [self.aiPlayerTwoNameText setEnabled:sender.isOn];
        [self.aiPlayerTwoNameText setBackgroundColor:sender.isOn? [UIColor whiteColor]:[UIColor lightGrayColor]];
    }
    if(sender == self.ai3Switch)
    {
        [self.aiPlayerThreeNameText setEnabled:sender.isOn];
        [self.aiPlayerThreeNameText setBackgroundColor:sender.isOn? [UIColor whiteColor]:[UIColor lightGrayColor]];
    }
    if(sender == self.ai4Switch)
    {
        [self.aiPlayerFourNameText setEnabled:sender.isOn];
        [self.aiPlayerFourNameText setBackgroundColor:sender.isOn? [UIColor whiteColor]:[UIColor lightGrayColor]];
    }

    _currectActivePlayers += sender.isOn? 1 : -1;
    for(UISwitch *sw in [self.view subviews])
    {
        if([sw isKindOfClass:[UISwitch class]] && sw.tag == PLAYER_SWITCH_TAG)
        {
            if(!sw.isOn)
            {
                [sw setEnabled:_currectActivePlayers != 4];
            }
        }
    }
    if(_currectActivePlayers == 0)
        self.playButton.hidden = YES;
    else
        self.playButton.hidden = NO;
}


-(void)viewDidLoad
{
    [super viewDidLoad];
    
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

    [self.navigationController setNavigationBarHidden:YES];
    
    [self defaultSetting];
    [self prepareTags];

    self.mapButton.layer.cornerRadius = UI_BUTTON_RADIUS;
    self.mapButton.clipsToBounds = YES;
    [self.mapButton setBackgroundImage:[UIImage imageNamed:@"black"] forState:UIControlStateHighlighted];

    [self playVideoBackground];

    //deserialize settings or get default
    self.settings = [SPETools loadGameSettings];
    if(!self.settings) self.settings = [[SPEGameSettings alloc] init];

    [self setValuesForControls];
}

-(void)setValuesForControls
{
    self.contractsLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)self.settings.cardLimit];
    self.contractsStepper.value = self.settings.cardLimit;
    [self.auctionSwitch setOn: self.settings.useAuction];

    self.contractExpiringStepper.value = self.settings.expireContracts;
    if(self.settings.expireContracts == 0)
    {
        self.contractExpiringLabel.text = R_OFF;
    }
    else
    {
        self.contractExpiringLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)self.settings.expireContracts];
    }

    switch(self.settings.mapType)
    {
        case europe:
            [self.mapButton setTitle:R_EUROPE forState:UIControlStateNormal];
            break;
        case unitedstates:
            [self.mapButton setTitle:R_EAST_US forState:UIControlStateNormal];
            break;
        case japan:
            [self.mapButton setTitle:R_JAPAN forState:UIControlStateNormal];
            break;
    }
    
}

SystemSoundID  clickSound;

-(void)viewDidDisappear:(BOOL)animated
{
    AudioServicesDisposeSystemSoundID(clickSound);
    [SPETools saveGameSettings:self.settings];
}

-(void)viewDidAppear:(BOOL)animated
{
    if(self.player)
        [self.player play];

    //------- sound init -------
    NSString *path;
    NSURL *pathURL;

    path  = [[NSBundle mainBundle] pathForResource:@"click3" ofType:@"wav"];
    pathURL = [NSURL fileURLWithPath : path];
    AudioServicesCreateSystemSoundID((__bridge CFURLRef) pathURL, &clickSound);

    self.savedGame = [SPETools loadGame];
    if(self.savedGame)
    {
        self.continueButton.hidden = NO;
    }
    else
    {
        self.continueButton.hidden = YES;
    }

}

-(void)defaultSetting
{
    _currectActivePlayers = 2;
    [self.hum1Switch setOn:YES];
    [self.ai1Switch setOn:YES];

    [self.playerNameText setBackgroundColor:[UIColor whiteColor]];
    [self.aiPlayerName setBackgroundColor:[UIColor whiteColor]];

    [self.playerTwoNameText setBackgroundColor:[UIColor lightGrayColor]];
    [self.playerThreeNameText setBackgroundColor:[UIColor lightGrayColor]];
    [self.playerFourNameText setBackgroundColor:[UIColor lightGrayColor]];
    [self.aiPlayerTwoNameText setBackgroundColor:[UIColor lightGrayColor]];
    [self.aiPlayerThreeNameText setBackgroundColor:[UIColor lightGrayColor]];
    [self.aiPlayerFourNameText setBackgroundColor:[UIColor lightGrayColor]];
}

-(void)prepareTags
{
    [self.playerNameText setTag:11];
    [self.playerTwoNameText setTag:12];
    [self.playerThreeNameText setTag:13];
    [self.playerFourNameText setTag:14];
    [self.aiPlayerName setTag:AI_TAG_RANGE+0];
    [self.aiPlayerTwoNameText setTag:AI_TAG_RANGE+1];
    [self.aiPlayerThreeNameText setTag:AI_TAG_RANGE+2];
    [self.aiPlayerFourNameText setTag:AI_TAG_RANGE+3];

    [self.hum1Switch setTag:PLAYER_SWITCH_TAG];
    [self.hum2Switch setTag:PLAYER_SWITCH_TAG];
    [self.hum3Switch setTag:PLAYER_SWITCH_TAG];
    [self.hum4Switch setTag:PLAYER_SWITCH_TAG];
    [self.ai1Switch setTag:PLAYER_SWITCH_TAG];
    [self.ai2Switch setTag:PLAYER_SWITCH_TAG];
    [self.ai3Switch setTag:PLAYER_SWITCH_TAG];
    [self.ai4Switch setTag:PLAYER_SWITCH_TAG];

}

-(BOOL)shouldPerformSegueWithIdentifier:(NSString *)identifier sender:(id)sender
{
    AudioServicesPlaySystemSound(clickSound);
    
    if(self.savedGame && [identifier isEqualToString:@"boardSegue"] && !confirmed)
    {
        [self.view addSubview:self.dim];
        [self.confirmDialogPlay.message setText:R_PLAY_CONFIRM];
        [self.view addSubview:self.confirmDialogPlay];
        //add recognizers to buttons
        UITapGestureRecognizer *tapYes = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapYesPlay)];
        [self.confirmDialogPlay.yesButton addGestureRecognizer:tapYes];

        UITapGestureRecognizer *tapNo = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapNoPlay)];
        [self.confirmDialogPlay.noButton addGestureRecognizer:tapNo];

        return NO;
    }

    return YES;
}

-(void)tapYesPlay
{
    AudioServicesPlaySystemSound(clickSound);
    [self.dim removeFromSuperview];
    [self.confirmDialogPlay removeFromSuperview];
    confirmed = YES;
    [self performSegueWithIdentifier:@"boardSegue" sender:nil];
}

-(void)tapNoPlay
{
    AudioServicesPlaySystemSound(clickSound);
    [self.dim removeFromSuperview];
    [self.confirmDialogPlay removeFromSuperview];
    confirmed = NO;
}

-(void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    if([segue.destinationViewController isKindOfClass:[SPEBoardViewController class]])
    {
        SPEBoardViewController *boardVC = (SPEBoardViewController*)segue.destinationViewController;

        if([segue.identifier isEqualToString:@"boardSegue"])
        {
            NSMutableArray *aiNames = [@[R_AI_1, R_AI_2, R_AI_3, R_AI_4] mutableCopy];
            NSArray *colors = @[PLAYER_COLOR1, PLAYER_COLOR2, PLAYER_COLOR3, PLAYER_COLOR4];

            NSMutableArray *players = [[NSMutableArray alloc] init];

            NSUInteger i = 1;

            NSArray* cont = ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? [self.playersContainerView subviews ]: [self.view subviews]);

            for(UITextField* fld in cont)
            {
                if([fld isKindOfClass:[UITextField class]])
                {
                    if(fld.isEnabled)
                    {
                        SPEPlayer *p = [[SPEPlayer alloc] init];
                        p.color = [colors objectAtIndex:i-1];
                        p.truckType = van;

                        if([fld.text isEqualToString:@""])
                        {
                            if(fld.tag >= AI_TAG_RANGE)
                            {
                                p.name = [aiNames objectAtIndex:(fld.tag-AI_TAG_RANGE)];
                                //[aiNames removeObjectAtIndex:0];
                            }
                            else
                            {
                                p.name = [NSString stringWithFormat:R_PLAYER, (unsigned long)i];
                            }
                        }
                        else
                        {
                            p.name = fld.text;
                            
//                            if(fld.tag >= AI_TAG_RANGE)
//                                [aiNames removeObjectAtIndex:(fld.tag-AI_TAG_RANGE)];
                        }

                        if(fld.tag > HUMAN_TAG_RANGE && fld.tag < AI_TAG_RANGE)
                        {
                            p.isAI = NO;
                        }
                        else if(fld.tag >= AI_TAG_RANGE)
                        {
                            p.isAI = YES;
                        }

                        [players addObject:p];
                        i++;
                    }
                }

            }

            SPECustomer *c1 = [[SPECustomer alloc] initWithName:@"" withLowerRange:1 withUpperRange:50];
            SPECustomer *c2 = [[SPECustomer alloc] initWithName:@"" withLowerRange:51 withUpperRange:60];
            SPECustomer *c3 = [[SPECustomer alloc] initWithName:@"" withLowerRange:61 withUpperRange:70];
            SPECustomer *c4 = [[SPECustomer alloc] initWithName:@"" withLowerRange:71 withUpperRange:80];
            SPECustomer *c5 = [[SPECustomer alloc] initWithName:@"" withLowerRange:81 withUpperRange:100];

            boardVC.game = [[SPEGameEngine alloc] initWithPlayers:[players copy]
                                                    withCustomers:@[c1,c2,c3,c4,c5]
                                                      withMapType:self.settings.mapType
                                                    withCardLimit:self.settings.cardLimit
                                                      withAuction:self.settings.useAuction
                                                     withExpiring:self.settings.expireContracts];
            boardVC.game.roadsAreClickable = NO;
            
        }
        else if([segue.identifier isEqualToString:@"boardContinueSegue"])
        {
            boardVC.game = self.savedGame;
        }

    }
    else if([segue.destinationViewController isKindOfClass:[SPEBoardDesignViewController class]])
    {
        SPEBoardDesignViewController  *boardVC = (SPEBoardDesignViewController*)segue.destinationViewController;

        NSMutableArray *players = [[NSMutableArray alloc] init];
        SPEPlayer *p = [[SPEPlayer alloc] init];
        p.name = @"dummy";
        [players addObject:p];
        SPECustomer *c1 = [[SPECustomer alloc] initWithName:@"" withLowerRange:1 withUpperRange:50];

        boardVC.game = [[SPEGameEngine alloc] initWithPlayers:[players copy]
                                                withCustomers:@[c1]
                                                  withMapType:_selectedMapType
                                                withCardLimit:(int)self.contractsStepper.value
                                                  withAuction:self.auctionSwitch.isOn
                                                 withExpiring:NO];
        boardVC.game.roadsAreClickable = YES;
    }
    else if([segue.destinationViewController isKindOfClass:[SPEStartupSettingsViewController class]])
    {
        SPEStartupSettingsViewController *settingsVC = (SPEStartupSettingsViewController*)segue.destinationViewController;
        settingsVC.settings = self.settings;
        settingsVC.delegate = self;
    }
}

-(void)didSetupGame:(SPEGameSettings *)settings
{
    self.settings = settings;
}



@end
