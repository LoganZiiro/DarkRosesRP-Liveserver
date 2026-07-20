import { ReactElement } from "react";
import AppStore from "./apps/AppStore";
import Business from "./apps/Business";
import Calculator from "./apps/Calculator";
import Camera from "./apps/Camera";
import Contacts from "./apps/Contacts";
import Gallery from "./apps/Gallery";
import GuessIt from "./apps/GuessIt";
import Spotlight from "./apps/Spotlight";
import Lovely from "./apps/Lovely";
import Mail from "./apps/Mail";
import Messages from "./apps/Messages";
import NeedIt from "./apps/NeedIt";
import News from "./apps/News";
import Notes from "./apps/Notes";
import Phone from "./apps/Phone";
import Settings from "./apps/Settings";
import Sneaky from "./apps/Sneaky";
import Stack from "./apps/Stack";
import Threadly from "./apps/Threadly";
import Voicemail from "./apps/Voicemail";
import WeazelNews from "./apps/WeazelNews";

export const elements: { [key: string]: ReactElement } = {
  ["phone"]: <Phone />,
  ["messages"]: <Messages />,
  ["contacts"]: <Contacts />,
  ["mail"]: <Mail />,
  ["camera"]: <Camera />,
  ["gallery"]: <Gallery />,
  ["spotlight"]: <Spotlight />,
  ["threadly"]: <Threadly />,
  ["lovely"]: <Lovely />,
  ["news"]: <News />,
  ["business"]: <Business />,
  ["notes"]: <Notes />,
  ["calculator"]: <Calculator />,
  ["appstore"]: <AppStore />,
  ["stack"]: <Stack />,
  ["sneaky"]: <Sneaky />,
  ["guessit"]: <GuessIt />,
  ["needit"]: <NeedIt />,
  ["settings"]: <Settings />,
  ["voicemail"]: <Voicemail setPage={() => {}} args={{}} />,
  ["weazelnews"]: <WeazelNews />,
};
