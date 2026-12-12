//
//  SPEStartupSettingsViewController.m
//  Spedition
//
//  Created by Hanzzo on 22.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEStartupSettingsViewController.h"

#import "SPEViewController.h"

@interface SPEStartupSettingsViewController ()
@property (weak, nonatomic) IBOutlet UILabel *cardLimitLabel;
@property (weak, nonatomic) IBOutlet UIButton *mapTypeButton;
@property (weak, nonatomic) IBOutlet UIStepper *contractSpinner;
@property (weak, nonatomic) IBOutlet UISwitch *useAuctionSwitch;
@property (weak, nonatomic) IBOutlet UIView *container;
@property (weak, nonatomic) IBOutlet UILabel *sett1Label;
@property (weak, nonatomic) IBOutlet UILabel *sett2LAbel;
@property (weak, nonatomic) IBOutlet UILabel *sett3Label;
@property (weak, nonatomic) IBOutlet UILabel *expiringLabel;
@property (weak, nonatomic) IBOutlet UIStepper *expiringStepper;

@property (nonatomic) UIImageView* bg;
@end

@implementation SPEStartupSettingsViewController
- (IBAction)saveButton:(id)sender
{
    [SPETools saveGameSettings:self.settings];

    [self.delegate didSetupGame:self.settings];
    [self dismissViewControllerAnimated:YES completion:nil];
}
- (IBAction)defaultButton:(id)sender
{
    self.settings = nil;
    self.settings = [[SPEGameSettings alloc] init];
    [self setValuesForControls];
}

- (IBAction)tapSpinner:(UIStepper *)sender
{
    self.cardLimitLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)self.contractSpinner.value];
    self.settings.cardLimit = (NSUInteger)self.contractSpinner.value;

}
- (IBAction)tapUseAuction:(UISwitch *)sender
{
    self.settings.useAuction = self.useAuctionSwitch.isOn;
}
- (IBAction)tapExpiringStepper:(UIStepper *)sender
{
    if(sender.value == 0) self.expiringLabel.text = @"off";
    else self.expiringLabel.text = [NSString stringWithFormat:@"%d", (int)sender.value];

    self.settings.expireContracts = (NSUInteger)sender.value;
}

- (IBAction)tapMap:(UIButton *)sender
{
    switch(self.settings.mapType) //current
    {
        case europe:
            self.settings.mapType = unitedstates;
            [self.mapTypeButton setTitle:R_EAST_US forState:UIControlStateNormal];
            break;
        case unitedstates:
            self.settings.mapType = japan;
            [self.mapTypeButton setTitle:R_JAPAN forState:UIControlStateNormal];
            break;
        case japan:
            self.settings.mapType = europe;
            [self.mapTypeButton setTitle:R_EUROPE forState:UIControlStateNormal];
            break;
    }
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    //----------background-----------
    [self.container setBackgroundColor:[[UIColor blackColor] colorWithAlphaComponent:0.5]];
    [self.container.layer setBorderColor:[UIColor whiteColor].CGColor];
    [self.container.layer setBorderWidth:1.0];

    CGFloat screenWidth = self.view.bounds.size.width;
    CGFloat screenHeight = self.view.bounds.size.height;
    CGFloat swp;
    if(screenHeight > screenWidth)
    {
        swp = screenWidth;
        screenWidth = screenHeight;
        screenHeight = swp;
    }
    UIImage *bgimg = [UIImage imageNamed:@"sett_bg1"];
    self.bg = [[UIImageView alloc] initWithImage:bgimg];
    [self.bg setFrame:CGRectMake(0, 0, screenWidth, screenHeight)];
    //[self.bg sizeToFit];
    [self.view insertSubview:self.bg atIndex:0];
    //-------------------------------

    //----rounded map button
    self.mapTypeButton.layer.cornerRadius = UI_BUTTON_RADIUS;
    [self.mapTypeButton setBackgroundImage:[UIImage imageNamed:@"black"] forState:UIControlStateHighlighted];

    [self setValuesForControls];

    //set dyn fontsize for labels:
    [self.sett1Label setAdjustsFontSizeToFitWidth:YES];
    [self.sett2LAbel setAdjustsFontSizeToFitWidth:YES];
    [self.sett3Label setAdjustsFontSizeToFitWidth:YES];

}

-(void)setValuesForControls
{
    self.cardLimitLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)self.settings.cardLimit];
    self.contractSpinner.value = self.settings.cardLimit;
    [self.useAuctionSwitch setOn: self.settings.useAuction];

    self.expiringStepper.value = self.settings.expireContracts;
    if(self.settings.expireContracts == 0)
    {
        self.expiringLabel.text = @"off";
    }
    else
    {
        self.expiringLabel.text = [NSString stringWithFormat:@"%lu", (unsigned long)self.settings.expireContracts];
    }

    switch(self.settings.mapType)
    {
        case europe:
            [self.mapTypeButton setTitle:R_EUROPE forState:UIControlStateNormal];
            break;
        case unitedstates:
            [self.mapTypeButton setTitle:R_EAST_US forState:UIControlStateNormal];
            break;
        case japan:
            [self.mapTypeButton setTitle:R_JAPAN forState:UIControlStateNormal];
            break;
    }

}



@end
