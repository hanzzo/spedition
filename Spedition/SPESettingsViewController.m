//
//  SPESettingsViewController.m
//  Spedition
//
//  Created by Hanzzo on 22.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//
#import <AVFoundation/AVFoundation.h>
#import "SPESettingsViewController.h"


@interface SPESettingsViewController ()
@property (weak, nonatomic) IBOutlet UILabel *Player1Label;
@property (weak, nonatomic) IBOutlet UILabel *Player2Label;
@property (weak, nonatomic) IBOutlet UILabel *Player3Label;
@property (weak, nonatomic) IBOutlet UILabel *Player4Label;

@property (weak, nonatomic) IBOutlet UILabel *Player1MoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *Player2MoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *Player3MoneyLabel;
@property (weak, nonatomic) IBOutlet UILabel *Player4MoneyLabel;

@property (weak, nonatomic) IBOutlet UIView *scoreView;
@property (weak, nonatomic) IBOutlet UIView *player1View;
@property (weak, nonatomic) IBOutlet UIView *player2View;
@property (weak, nonatomic) IBOutlet UIView *player3View;
@property (weak, nonatomic) IBOutlet UIView *player4View;

@property (weak, nonatomic) IBOutlet UILabel *contractsLeftLabel;

@end

@implementation SPESettingsViewController
@synthesize delegate;

- (IBAction)resumeTap:(UIButton *)sender
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)endTap:(UIButton *)sender
{

    id<SPEGameEndDelegate> strongDelegate = self.delegate;
    [strongDelegate endGame];

    [self dismissViewControllerAnimated:YES completion:nil];

}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self)
    {
        // Custom initialization
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.

    NSSortDescriptor* sortByMoney = [NSSortDescriptor sortDescriptorWithKey:@"money" ascending:NO];
    NSArray* sortedPlayers = [self.game.players sortedArrayUsingDescriptors:@[sortByMoney]];

    self.scoreView.layer.borderWidth = 3.0;
    self.scoreView.layer.borderColor = [UIColor whiteColor].CGColor;

    SPEPlayer *p1 =  ((SPEPlayer*)[sortedPlayers objectAtIndex:0]);
    self.Player1Label.text = p1.name;
    //self.Player1MoneyLabel.text = [SPETools getMoneyStringFromInt:p1.money];
    self.player1View.backgroundColor = p1.color;
    self.player1View.layer.cornerRadius = 8.0;

    if([self.game.players count]>1)
    {
        SPEPlayer *p2 =  ((SPEPlayer*)[sortedPlayers objectAtIndex:1]);
        self.Player2Label.text = p2.name;
        //self.Player2MoneyLabel.text = [SPETools getMoneyStringFromInt:p2.money];
        self.player2View.backgroundColor = p2.color;
        //self.player2View.layer.borderColor = [UIColor blackColor].CGColor;
        //self.player2View.layer.borderWidth = 3.0;
        self.player2View.layer.cornerRadius = 8.0;
        self.player2View.hidden = NO;
    }
    else self.player2View.hidden = YES;

    if([self.game.players count]>2)
    {
        SPEPlayer *p3 =  ((SPEPlayer*)[sortedPlayers objectAtIndex:2]);
        self.Player3Label.text = p3.name;
        //self.Player3MoneyLabel.text = [SPETools getMoneyStringFromInt:p3.money];
        self.player3View.backgroundColor = p3.color;
        //self.player3View.layer.borderColor = [UIColor blackColor].CGColor;
        //self.player3View.layer.borderWidth = 3.0;
        self.player3View.layer.cornerRadius = 8.0;
        self.player3View.hidden = NO;

    }
    else self.player3View.hidden = YES;

    if([self.game.players count]>3)
    {
        SPEPlayer *p4 =  ((SPEPlayer*)[sortedPlayers objectAtIndex:3]);
        self.Player4Label.text = p4.name;
        //self.Player4MoneyLabel.text = [SPETools getMoneyStringFromInt:p4.money];
        self.player4View.backgroundColor = p4.color;
        //self.player4View.layer.borderColor = [UIColor blackColor].CGColor;
        //self.player4View.layer.borderWidth = 3.0;
        self.player4View.layer.cornerRadius = 8.0;
        self.player4View.hidden = NO;
    }
    else self.player4View.hidden = YES;



}





@end
