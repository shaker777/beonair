//
//  SpeakermateAppDelegate_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 07.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CustomAlertView.h"

@interface SpeakermateAppDelegate_iPhone  : NSObject {
    
    UIWindow *window;
    UINavigationController *navigationController;
}

@property (nonatomic, retain) IBOutlet UIWindow *window;
@property (nonatomic, retain) IBOutlet UINavigationController *navigationController;

@end
